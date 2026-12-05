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
class AndroidDatabaseKeyVault(context: Context) {
    private val appContext = context.applicationContext
    private val directory = File(appContext.noBackupFilesDir, STORAGE_DIRECTORY)
    private val databaseFile = File(directory, DATABASE_FILE)
    private val envelopeFile = File(directory, ENVELOPE_FILE)
    private val alias = "${appContext.packageName}.together.database-key.v1"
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

    companion object {
        private const val STORAGE_DIRECTORY = "together/private-data-v1"
        private const val DATABASE_FILE = "together.db"
        private const val ENVELOPE_FILE = "database-key-envelope.v1"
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
        return EnvelopeSnapshot(databaseExists = databaseFile.exists(), envelope = envelope)
    }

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
