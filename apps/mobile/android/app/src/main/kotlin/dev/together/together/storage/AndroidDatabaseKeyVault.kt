package dev.together.together.storage

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.AtomicFile
import java.io.File
import java.io.FileNotFoundException
import java.io.FileOutputStream
import java.nio.charset.StandardCharsets
import java.security.KeyStore
import java.security.SecureRandom
import java.util.concurrent.ConcurrentHashMap
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

/**
 * Production Android boundary for a device-bound database key.
 *
 * This class manages only the key envelope. It deliberately does not create, open or migrate the
 * encrypted database. Both files are assigned below [Context.noBackupFilesDir].
 */
class AndroidDatabaseKeyVault private constructor(
    context: Context,
    storageDirectory: String,
    aliasValue: String,
    private val syntheticNamespace: String?,
) {
    constructor(context: Context) : this(
        context,
        STORAGE_DIRECTORY,
        "${context.applicationContext.packageName}.together.database-key.v1",
        null,
    )

    /** Isolated debug/instrumentation storage; never overlaps the production vault. */
    internal constructor(context: Context, syntheticNamespace: String) : this(
        context,
        syntheticDirectory(syntheticNamespace),
        syntheticAlias(context, syntheticNamespace),
        syntheticNamespace,
    )

    private val appContext = context.applicationContext
    private val directory = File(appContext.noBackupFilesDir, storageDirectory)
    private val databaseFile = File(directory, DATABASE_FILE)
    private val envelopeFile = File(directory, ENVELOPE_FILE)
    private val alias = aliasValue
    private val manager = DatabaseKeyEnvelopeManager(
        artifacts = AtomicFileKeyEnvelopeArtifacts(directory, envelopeFile, databaseFile),
        keystore = AndroidKeystoreWrappingPort(alias),
        packageName = appContext.packageName,
        keyAlias = alias,
        coordinationKey = "${databaseFile.absolutePath}\u0000$alias",
        random = SecureRandom(),
    )

    /** Call only from an explicitly approved first-install flow before any database exists. */
    fun initializeFreshKey(): DatabaseKeyMaterial = manager.initializeFresh()

    /** Call for normal startup. Existing ciphertext and the envelope must both already exist. */
    fun retrieveKeyForExistingDatabase(): DatabaseKeyMaterial = manager.loadExisting()

    /** The future C.3 database opener uses this path; this milestone never creates the file. */
    internal fun databaseFileForStorageLifecycle(): File = databaseFile

    internal fun deleteSyntheticDatabaseOnly() {
        check(syntheticNamespace != null) { "Production storage cannot use test cleanup" }
        val roots = listOf(
            databaseFile,
            File("${databaseFile.path}.restore-old"),
            File("${databaseFile.path}.restore-new"),
            File("${databaseFile.path}.restore-preview"),
        )
        val sidecars = roots.flatMap { root ->
            listOf(
                root,
                File("${root.path}-wal"),
                File("${root.path}-shm"),
                File("${root.path}-journal"),
                File("${root.path}-mj"),
            )
        }
        val temporaryPrefixes = listOf(
            "${databaseFile.path}.portable-",
            "${databaseFile.path}.restore-source-",
            "${databaseFile.path}.restore-preview-source-",
        )
        val temporary = databaseFile.parentFile?.listFiles().orEmpty().filter { file ->
            file.isFile && temporaryPrefixes.any { prefix ->
                file.path.startsWith(prefix)
            }
        }
        (sidecars + temporary).distinctBy(File::getAbsolutePath).forEach { file ->
            if (file.exists() && !file.delete()) {
                error("Could not clean synthetic database file")
            }
        }
    }

    internal fun deleteSyntheticEnvelopeOnly() {
        check(syntheticNamespace != null) { "Production storage cannot use test cleanup" }
        AtomicFile(envelopeFile).delete()
    }

    internal fun deleteSyntheticWrappingAliasOnly() {
        check(syntheticNamespace != null) { "Production storage cannot use test cleanup" }
        val store = KeyStore.getInstance(ANDROID_KEYSTORE).apply { load(null) }
        if (store.containsAlias(alias)) store.deleteEntry(alias)
    }

    internal fun malformSyntheticEnvelope() {
        check(syntheticNamespace != null) { "Production storage cannot use test cleanup" }
        if (!directory.exists() && !directory.mkdirs()) {
            error("Could not create synthetic storage directory")
        }
        val atomicFile = AtomicFile(envelopeFile)
        val stream = atomicFile.startWrite()
        try {
            stream.write(byteArrayOf(0x01, 0x02, 0x03))
            stream.fd.sync()
            atomicFile.finishWrite(stream)
        } catch (failure: Exception) {
            atomicFile.failWrite(stream)
            throw failure
        }
    }

    /** Leaves an unfinished, synced AtomicFile update for a debug process-restart test. */
    internal fun leaveSyntheticEnvelopeWriteAt(stage: String) {
        val namespace = syntheticNamespace
            ?: error("Only a synthetic test vault supports this operation")
        require(stage in setOf("before-write", "during-write", "after-sync"))
        val atomicFile = AtomicFile(envelopeFile)
        val stream = atomicFile.startWrite()
        try {
            if (stage != "before-write") {
                stream.write(
                    "synthetic-interrupted-envelope".toByteArray(StandardCharsets.US_ASCII),
                )
            }
            if (stage == "after-sync") stream.fd.sync()
            check(interruptedSyntheticWrites.putIfAbsent(namespace, stream) == null) {
                "A synthetic interrupted write is already pending"
            }
        } catch (failure: Exception) {
            atomicFile.failWrite(stream)
            throw failure
        }
        // Keep the descriptor open. The test harness force-stops this process;
        // a fresh process must recover the previous committed envelope.
    }

    internal fun cleanupSyntheticNamespace() {
        check(syntheticNamespace != null) { "Production storage cannot use test cleanup" }
        deleteSyntheticDatabaseOnly()
        deleteSyntheticEnvelopeOnly()
        val store = KeyStore.getInstance(ANDROID_KEYSTORE).apply { load(null) }
        if (store.containsAlias(alias)) store.deleteEntry(alias)
        if (directory.exists() && !directory.deleteRecursively()) {
            error("Could not clean synthetic storage directory")
        }
    }

    companion object {
        private const val STORAGE_DIRECTORY = "together/private-data-v1"
        private const val DATABASE_FILE = "together.db"
        private const val ENVELOPE_FILE = "database-key-envelope.v1"
        private const val ANDROID_KEYSTORE = "AndroidKeyStore"
        private val interruptedSyntheticWrites = ConcurrentHashMap<String, FileOutputStream>()

        private fun syntheticDirectory(namespace: String): String {
            require(namespace.matches(Regex("^c3-test-[a-zA-Z0-9-]{1,48}$")))
            return "together/c3-test/$namespace"
        }

        private fun syntheticAlias(context: Context, namespace: String): String {
            syntheticDirectory(namespace)
            val suffix = java.security.MessageDigest.getInstance("SHA-256")
                .digest(namespace.toByteArray(Charsets.UTF_8))
                .take(8)
                .joinToString("") { byte -> "%02x".format(byte) }
            return "${context.applicationContext.packageName}.together.c3test.$suffix"
        }
    }
}

/** AtomicFile-backed app-private artifacts. No directory or file is created by snapshot(). */
internal class AtomicFileKeyEnvelopeArtifacts(
    private val directory: File,
    private val envelopeFile: File,
    private val databaseFile: File,
) : KeyEnvelopeArtifacts {
    override fun snapshot(): EnvelopeSnapshot {
        if (directory.exists() && !directory.isDirectory) {
            throw IllegalStateException("Protected storage path is not a directory")
        }
        val envelope = try {
            AtomicFile(envelopeFile).openRead().use { it.readBytes() }
        } catch (_: FileNotFoundException) {
            null
        }
        return EnvelopeSnapshot(
            databaseExists = databaseArtifacts().any(File::exists),
            envelope = envelope,
        )
    }

    private fun databaseArtifacts(): List<File> = listOf(
        databaseFile,
        File("${databaseFile.path}-wal"),
        File("${databaseFile.path}-shm"),
        File("${databaseFile.path}-journal"),
        File("${databaseFile.path}-mj"),
        File("${databaseFile.path}.restore-old"),
        File("${databaseFile.path}.restore-new"),
        File("${databaseFile.path}.restore-preview"),
    )

    override fun writeEnvelopeAtomically(envelope: ByteArray) {
        if (!directory.exists() && !directory.mkdirs()) {
            throw IllegalStateException("Could not create protected app-private storage")
        }
        if (!directory.isDirectory || !directory.canWrite()) {
            throw IllegalStateException("Protected app-private storage is not writable")
        }
        val atomicFile = AtomicFile(envelopeFile)
        var stream: FileOutputStream? = null
        try {
            stream = atomicFile.startWrite()
            stream.write(envelope)
            stream.fd.sync()
            atomicFile.finishWrite(stream)
            stream = null
        } catch (failure: Exception) {
            stream?.let(atomicFile::failWrite)
            throw failure
        }
    }
}

/** AES-256-GCM key wrapper backed by a non-exportable Android Keystore AES key. */
internal class AndroidKeystoreWrappingPort(private val alias: String) : KeystoreWrappingPort {
    override fun lookup(): WrappingKeyLookup {
        val store = keyStore()
        if (!store.containsAlias(alias)) return WrappingKeyLookup.Missing
        val key = store.getKey(alias, null)
            ?: throw IllegalStateException("Android Keystore returned no key for an existing alias")
        if (key !is SecretKey || !key.algorithm.equals(KeyProperties.KEY_ALGORITHM_AES, ignoreCase = true)) {
            throw IllegalStateException("Android Keystore alias is not an AES secret key")
        }
        return WrappingKeyLookup.Present(key)
    }

    override fun createForFreshInitialization(): SecretKey {
        val store = keyStore()
        if (store.containsAlias(alias)) {
            throw IllegalStateException("Refusing to replace an existing Android Keystore alias")
        }
        val generator = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, ANDROID_KEYSTORE)
        generator.init(
            KeyGenParameterSpec.Builder(
                alias,
                KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT,
            )
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .setKeySize(WRAPPING_KEY_BITS)
                .setRandomizedEncryptionRequired(true)
                .setUserAuthenticationRequired(false)
                .build(),
        )
        return generator.generateKey()
    }

    override fun seal(key: SecretKey, plaintext: ByteArray, associatedData: ByteArray): SealedKey {
        val cipher = Cipher.getInstance(AES_GCM_TRANSFORMATION)
        cipher.init(Cipher.ENCRYPT_MODE, key)
        cipher.updateAAD(associatedData)
        val ciphertext = cipher.doFinal(plaintext)
        val iv = cipher.iv ?: run {
            ciphertext.fill(0)
            throw IllegalStateException("Android Keystore did not provide an AES-GCM nonce")
        }
        return SealedKey(iv.copyOf(), ciphertext)
    }

    override fun open(key: SecretKey, sealed: SealedKey, associatedData: ByteArray): ByteArray {
        val cipher = Cipher.getInstance(AES_GCM_TRANSFORMATION)
        cipher.init(Cipher.DECRYPT_MODE, key, GCMParameterSpec(GCM_TAG_BITS, sealed.iv))
        cipher.updateAAD(associatedData)
        return cipher.doFinal(sealed.ciphertextAndTag)
    }

    private fun keyStore(): KeyStore = KeyStore.getInstance(ANDROID_KEYSTORE).apply { load(null) }

    private companion object {
        const val ANDROID_KEYSTORE = "AndroidKeyStore"
        const val AES_GCM_TRANSFORMATION = "AES/GCM/NoPadding"
        const val WRAPPING_KEY_BITS = 256
        const val GCM_TAG_BITS = 128
    }
}
