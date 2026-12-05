package dev.together.together.storage

import java.io.Closeable
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.nio.charset.StandardCharsets
import java.security.GeneralSecurityException
import java.security.SecureRandom
import java.util.concurrent.ConcurrentHashMap
import javax.crypto.AEADBadTagException
import javax.crypto.SecretKey

/** Fail-closed errors exposed by the native key-envelope boundary. Messages contain no secrets. */
sealed class DatabaseKeyFailure(message: String, cause: Throwable? = null) :
    Exception(message, cause)

class MissingKeyEnvelope : DatabaseKeyFailure("The encrypted database key envelope is missing")
class MissingWrappingKey : DatabaseKeyFailure("The Android Keystore wrapping key is missing")
class MalformedKeyEnvelope(cause: Throwable? = null) :
    DatabaseKeyFailure("The encrypted database key envelope is malformed or unsupported", cause)
class EnvelopeAuthenticationFailure(cause: Throwable) :
    DatabaseKeyFailure("The encrypted database key envelope could not be authenticated", cause)
class InconsistentKeyArtifacts :
    DatabaseKeyFailure("Encrypted storage artifacts are incomplete or inconsistent")
class OrphanedWrappingKey :
    DatabaseKeyFailure("A Keystore wrapping key exists without its envelope")
class KeystoreUnavailable(cause: Throwable? = null) :
    DatabaseKeyFailure("Android Keystore is unavailable; retry without changing stored data", cause)
class KeyEnvelopePersistenceFailure(cause: Throwable) :
    DatabaseKeyFailure("The key envelope could not be persisted atomically", cause)
class KeyEnvelopeOperationFailure(cause: Throwable) :
    DatabaseKeyFailure("The encrypted database key could not be prepared", cause)

/** A short-lived holder. Each use receives a temporary copy that is cleared after the callback. */
class DatabaseKeyMaterial internal constructor(key: ByteArray) : Closeable {
    private var bytes: ByteArray? = key.copyOf()

    @Synchronized
    fun <T> useBytes(block: (ByteArray) -> T): T {
        val temporary = (bytes ?: throw IllegalStateException("Key material is closed")).copyOf()
        return try {
            block(temporary)
        } finally {
            temporary.fill(0)
        }
    }

    @Synchronized
    override fun close() {
        bytes?.fill(0)
        bytes = null
    }
}

internal data class EnvelopeSnapshot(
    val databaseExists: Boolean,
    val envelope: ByteArray?,
)

internal interface KeyEnvelopeArtifacts {
    @Throws(Exception::class)
    fun snapshot(): EnvelopeSnapshot

    /** Must atomically replace the envelope and preserve the previous file on failure. */
    @Throws(Exception::class)
    fun writeEnvelopeAtomically(envelope: ByteArray)
}

internal sealed interface WrappingKeyLookup {
    data object Missing : WrappingKeyLookup
    data class Present(val key: SecretKey) : WrappingKeyLookup
}

internal data class SealedKey(val iv: ByteArray, val ciphertextAndTag: ByteArray)

internal interface KeystoreWrappingPort {
    @Throws(Exception::class)
    fun lookup(): WrappingKeyLookup

    /** Creates the alias only if it is absent. It must never replace an existing alias. */
    @Throws(Exception::class)
    fun createForFreshInitialization(): SecretKey

    @Throws(Exception::class)
    fun seal(key: SecretKey, plaintext: ByteArray, associatedData: ByteArray): SealedKey

    @Throws(Exception::class)
    fun open(key: SecretKey, sealed: SealedKey, associatedData: ByteArray): ByteArray
}

/**
 * Owns only the database-key envelope. It never creates or opens a database.
 *
 * Fresh initialization is a separate, explicit call. Existing-key retrieval requires both the
 * envelope and the database file. No persisted state marker can authorize database recreation.
 */
internal class DatabaseKeyEnvelopeManager(
    private val artifacts: KeyEnvelopeArtifacts,
    private val keystore: KeystoreWrappingPort,
    private val packageName: String,
    private val keyAlias: String,
    coordinationKey: String,
    private val random: SecureRandom = SecureRandom(),
) {
    private val lock = locks.computeIfAbsent(coordinationKey) { Any() }

    fun initializeFresh(): DatabaseKeyMaterial = synchronized(lock) {
        val snapshot = readSnapshot()
        if (snapshot.databaseExists || snapshot.envelope != null) {
            throw InconsistentKeyArtifacts()
        }
        when (val alias = lookupAlias()) {
            WrappingKeyLookup.Missing -> Unit
            is WrappingKeyLookup.Present -> throw OrphanedWrappingKey()
        }

        var plaintext: ByteArray? = null
        var encoded: ByteArray? = null
        var sealed: SealedKey? = null
        try {
            val wrappingKey = try {
                keystore.createForFreshInitialization()
            } catch (failure: DatabaseKeyFailure) {
                throw failure
            } catch (failure: Exception) {
                throw KeystoreUnavailable(failure)
            }
            plaintext = ByteArray(DATABASE_KEY_BYTES).also(random::nextBytes)
            sealed = try {
                keystore.seal(wrappingKey, plaintext, associatedData())
            } catch (failure: Exception) {
                throw KeyEnvelopeOperationFailure(failure)
            }
            encoded = EnvelopeCodec.encode(sealed)
            try {
                artifacts.writeEnvelopeAtomically(encoded)
            } catch (failure: Exception) {
                throw KeyEnvelopePersistenceFailure(failure)
            }
            DatabaseKeyMaterial(plaintext)
        } finally {
            plaintext?.fill(0)
            encoded?.fill(0)
            sealed?.iv?.fill(0)
            sealed?.ciphertextAndTag?.fill(0)
        }
    }

    fun loadExisting(): DatabaseKeyMaterial = synchronized(lock) {
        val snapshot = readSnapshot()
        val encoded = snapshot.envelope ?: throw MissingKeyEnvelope()
        if (!snapshot.databaseExists) throw InconsistentKeyArtifacts()

        val parsed = EnvelopeCodec.decode(encoded)
        val wrappingKey = when (val alias = lookupAlias()) {
            WrappingKeyLookup.Missing -> throw MissingWrappingKey()
            is WrappingKeyLookup.Present -> alias.key
        }
        var plaintext: ByteArray? = null
        try {
            plaintext = try {
                keystore.open(wrappingKey, parsed, associatedData())
            } catch (failure: AEADBadTagException) {
                throw EnvelopeAuthenticationFailure(failure)
            } catch (failure: DatabaseKeyFailure) {
                throw failure
            } catch (failure: Exception) {
                if (failure is GeneralSecurityException) {
                    throw KeystoreUnavailable(failure)
                }
                throw KeystoreUnavailable(failure)
            }
            if (plaintext.size != DATABASE_KEY_BYTES) throw MalformedKeyEnvelope()
            DatabaseKeyMaterial(plaintext)
        } finally {
            encoded.fill(0)
            parsed.iv.fill(0)
            parsed.ciphertextAndTag.fill(0)
            plaintext?.fill(0)
        }
    }

    private fun readSnapshot(): EnvelopeSnapshot = try {
        artifacts.snapshot()
    } catch (failure: Exception) {
        throw KeyEnvelopeOperationFailure(failure)
    }

    private fun lookupAlias(): WrappingKeyLookup = try {
        keystore.lookup()
    } catch (failure: Exception) {
        throw KeystoreUnavailable(failure)
    }

    private fun associatedData(): ByteArray =
        "$AAD_PREFIX\u0000$packageName\u0000$keyAlias".toByteArray(StandardCharsets.UTF_8)

    companion object {
        private const val DATABASE_KEY_BYTES = 32
        private const val AAD_PREFIX = "Together.DatabaseKeyEnvelope.v1"
        private val locks = ConcurrentHashMap<String, Any>()
    }
}

/** Strict binary serialization; unknown versions and malformed lengths are never ignored. */
internal object EnvelopeCodec {
    private val magic = "TGTKEY01".toByteArray(StandardCharsets.US_ASCII)
    private const val VERSION = 1
    private const val IV_BYTES = 12
    private const val CIPHERTEXT_AND_TAG_BYTES = 32 + 16
    private const val ENCODED_BYTES = 8 + 4 + 1 + IV_BYTES + 4 + CIPHERTEXT_AND_TAG_BYTES

    fun encode(value: SealedKey): ByteArray {
        require(value.iv.size == IV_BYTES)
        require(value.ciphertextAndTag.size == CIPHERTEXT_AND_TAG_BYTES)
        return ByteBuffer.allocate(ENCODED_BYTES).order(ByteOrder.BIG_ENDIAN)
            .put(magic)
            .putInt(VERSION)
            .put(IV_BYTES.toByte())
            .put(value.iv)
            .putInt(CIPHERTEXT_AND_TAG_BYTES)
            .put(value.ciphertextAndTag)
            .array()
    }

    fun decode(encoded: ByteArray): SealedKey {
        if (encoded.size != ENCODED_BYTES) throw MalformedKeyEnvelope()
        return try {
            val buffer = ByteBuffer.wrap(encoded).order(ByteOrder.BIG_ENDIAN)
            val foundMagic = ByteArray(magic.size).also(buffer::get)
            if (!foundMagic.contentEquals(magic)) throw MalformedKeyEnvelope()
            val version = buffer.int
            if (version != VERSION) throw MalformedKeyEnvelope()
            val ivLength = buffer.get().toInt() and 0xff
            if (ivLength != IV_BYTES) throw MalformedKeyEnvelope()
            val iv = ByteArray(ivLength).also(buffer::get)
            val ciphertextLength = buffer.int
            if (ciphertextLength != CIPHERTEXT_AND_TAG_BYTES || buffer.remaining() != ciphertextLength) {
                iv.fill(0)
                throw MalformedKeyEnvelope()
            }
            val ciphertext = ByteArray(ciphertextLength).also(buffer::get)
            SealedKey(iv, ciphertext)
        } catch (failure: DatabaseKeyFailure) {
            throw failure
        } catch (failure: Exception) {
            throw MalformedKeyEnvelope(failure)
        }
    }
}
