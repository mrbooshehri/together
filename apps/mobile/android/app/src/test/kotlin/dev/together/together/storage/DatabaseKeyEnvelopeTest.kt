package dev.together.together.storage

import java.security.SecureRandom
import java.util.concurrent.CountDownLatch
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicInteger
import javax.crypto.Cipher
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec
import javax.crypto.spec.SecretKeySpec
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class DatabaseKeyEnvelopeTest {
    @Test
    fun explicitFreshInitializationCreatesOneRandom256BitKeyAndEnvelope() {
        val artifacts = MemoryArtifacts()
        val keystore = MemoryWrappingPort()
        val manager = manager(artifacts, keystore)

        val material = manager.initializeFresh()
        val key = material.useBytes { it.copyOf() }
        var borrowedBytes: ByteArray? = null
        material.useBytes { borrowedBytes = it }

        assertEquals(32, key.size)
        assertTrue(requireNotNull(borrowedBytes).all { it == 0.toByte() })
        assertNotNull(artifacts.envelope)
        assertEquals(1, keystore.createCount.get())
        assertFalse(artifacts.databaseExists)
        material.close()
        assertFails<IllegalStateException> { material.useBytes { } }
        key.fill(0)
    }

    @Test
    fun existingKeyCanBeRetrievedAfterManagerRecreationOnlyWhenDatabaseExists() {
        val artifacts = MemoryArtifacts()
        val keystore = MemoryWrappingPort()
        val first = manager(artifacts, keystore).initializeFresh()
        val expected = first.useBytes { it.copyOf() }
        first.close()
        artifacts.databaseExists = true

        val restartedManager = manager(artifacts, keystore)
        val reopened = restartedManager.loadExisting()
        reopened.useBytes { assertArrayEquals(expected, it) }
        assertEquals(1, keystore.createCount.get())
        assertTrue(artifacts.databaseExists)
        expected.fill(0)
        reopened.close()
    }

    @Test
    fun missingAliasPreservesDatabaseAndEnvelope() {
        val (artifacts, keystore) = initializedArtifacts()
        val before = artifacts.copyState()
        val createsBefore = keystore.createCount.get()
        keystore.present = false

        assertFails<MissingWrappingKey> { manager(artifacts, keystore).loadExisting() }
        assertEquals(createsBefore, keystore.createCount.get())
        assertTrue(artifacts.sameState(before))
    }

    @Test
    fun missingEnvelopeDoesNotCreateOrReplaceKey() {
        val artifacts = MemoryArtifacts().apply { databaseExists = true }
        val keystore = MemoryWrappingPort()

        assertFails<MissingKeyEnvelope> { manager(artifacts, keystore).loadExisting() }
        assertEquals(0, keystore.createCount.get())
        assertFalse(artifacts.present)
    }

    @Test
    fun inaccessibleStorageIsTypedAndDoesNotMutateArtifacts() {
        val artifacts = MemoryArtifacts().apply { databaseExists = true; failSnapshot = true }
        val keystore = MemoryWrappingPort()

        assertFails<KeyEnvelopeOperationFailure> { manager(artifacts, keystore).loadExisting() }
        assertEquals(0, keystore.createCount.get())
        assertNull(artifacts.envelope)
        assertTrue(artifacts.databaseExists)
    }

    @Test
    fun malformedAndTamperedEnvelopesFailWithoutMutation() {
        val (malformed, malformedKeystore) = initializedArtifacts()
        malformed.envelope = byteArrayOf(1, 2, 3)
        val malformedBefore = malformed.copyState()
        assertFails<MalformedKeyEnvelope> { manager(malformed, malformedKeystore).loadExisting() }
        assertTrue(malformed.sameState(malformedBefore))

        val (unsupported, unsupportedKeystore) = initializedArtifacts()
        unsupported.envelope!![11] = 2
        val unsupportedBefore = unsupported.copyState()
        assertFails<MalformedKeyEnvelope> { manager(unsupported, unsupportedKeystore).loadExisting() }
        assertTrue(unsupported.sameState(unsupportedBefore))

        val (tampered, tamperedKeystore) = initializedArtifacts()
        tampered.envelope!![tampered.envelope!!.lastIndex] =
            (tampered.envelope!!.last().toInt() xor 0x20).toByte()
        val tamperedBefore = tampered.copyState()
        assertFails<EnvelopeAuthenticationFailure> {
            manager(tampered, tamperedKeystore).loadExisting()
        }
        assertTrue(tampered.sameState(tamperedBefore))
    }

    @Test
    fun transientKeystoreLookupFailureIsRetryableAndDoesNotRegenerate() {
        val (artifacts, keystore) = initializedArtifacts()
        val before = artifacts.copyState()
        val createsBefore = keystore.createCount.get()
        keystore.failLookup = true
        val manager = manager(artifacts, keystore)

        assertFails<KeystoreUnavailable> { manager.loadExisting() }
        assertEquals(createsBefore, keystore.createCount.get())
        assertTrue(artifacts.sameState(before))
        keystore.failLookup = false
        val material = manager.loadExisting()
        assertEquals(createsBefore, keystore.createCount.get())
        assertTrue(artifacts.sameState(before))
        material.close()
    }

    @Test
    fun interruptedAtomicMetadataWriteLeavesOrphanAliasAndNeverRegenerates() {
        val artifacts = MemoryArtifacts().apply { failWrite = true }
        val keystore = MemoryWrappingPort()
        val manager = manager(artifacts, keystore)

        assertFails<KeyEnvelopePersistenceFailure> { manager.initializeFresh() }
        assertFalse(artifacts.present)
        assertEquals(1, keystore.createCount.get())

        assertFails<OrphanedWrappingKey> { manager.initializeFresh() }
        assertFalse(artifacts.present)
        assertEquals(1, keystore.createCount.get())
    }

    @Test
    fun databaseMissingAfterEnvelopeOrPersistedStateReplayFailsClosed() {
        val (artifacts, keystore) = initializedArtifacts()
        artifacts.databaseExists = false
        val before = artifacts.copyState()
        val createsBefore = keystore.createCount.get()
        val manager = manager(artifacts, keystore)

        assertFails<InconsistentKeyArtifacts> { manager.loadExisting() }
        assertFails<InconsistentKeyArtifacts> { manager.initializeFresh() }
        assertEquals(createsBefore, keystore.createCount.get())
        assertTrue(artifacts.sameState(before))
    }

    @Test
    fun orphanedKeystoreAliasBlocksFreshInitialization() {
        val artifacts = MemoryArtifacts()
        val keystore = MemoryWrappingPort().apply { present = true }

        assertFails<OrphanedWrappingKey> { manager(artifacts, keystore).initializeFresh() }
        assertEquals(0, keystore.createCount.get())
        assertFalse(artifacts.present)
    }

    @Test
    fun concurrentFreshInitializationsAreSerialized() {
        val artifacts = MemoryArtifacts()
        val keystore = MemoryWrappingPort()
        val managers = (0 until 8).map { manager(artifacts, keystore) }
        val start = CountDownLatch(1)
        val done = CountDownLatch(managers.size)
        val successes = AtomicInteger()
        val failures = AtomicInteger()
        val unexpectedFailure = java.util.concurrent.atomic.AtomicReference<Throwable?>()
        val executor = Executors.newFixedThreadPool(managers.size)

        managers.forEach { instance ->
            executor.execute {
                try {
                    start.await()
                    instance.initializeFresh().use {
                        successes.incrementAndGet()
                    }
                } catch (_: InconsistentKeyArtifacts) {
                    failures.incrementAndGet()
                } catch (unexpected: Exception) {
                    unexpectedFailure.compareAndSet(null, unexpected)
                } finally {
                    done.countDown()
                }
            }
        }
        start.countDown()

        assertTrue(done.await(10, TimeUnit.SECONDS))
        executor.shutdownNow()
        assertEquals(1, successes.get())
        assertEquals(managers.size - 1, failures.get())
        assertNull(unexpectedFailure.get())
        assertEquals(1, keystore.createCount.get())
        assertNotNull(artifacts.envelope)
    }

    private fun initializedArtifacts(): Pair<MemoryArtifacts, MemoryWrappingPort> {
        val artifacts = MemoryArtifacts()
        val keystore = MemoryWrappingPort()
        val material = manager(artifacts, keystore).initializeFresh()
        material.close()
        artifacts.databaseExists = true
        return artifacts to keystore
    }

    private fun manager(artifacts: MemoryArtifacts, keystore: MemoryWrappingPort) =
        DatabaseKeyEnvelopeManager(
            artifacts = artifacts,
            keystore = keystore,
            packageName = "synthetic.together.test",
            keyAlias = "synthetic.together.key.v1",
            coordinationKey = "test-storage-${System.identityHashCode(artifacts)}",
            random = SecureRandom(byteArrayOf(1, 2, 3, 4)),
        )

    private class MemoryArtifacts : KeyEnvelopeArtifacts {
        @Volatile
        var envelope: ByteArray? = null
        @Volatile
        var databaseExists = false
        @Volatile
        var failWrite = false
        var failSnapshot = false
        val present: Boolean get() = envelope != null

        override fun snapshot(): EnvelopeSnapshot {
            if (failSnapshot) throw IllegalStateException("synthetic inaccessible storage")
            return EnvelopeSnapshot(databaseExists, envelope?.copyOf())
        }

        override fun writeEnvelopeAtomically(envelope: ByteArray) {
            if (failWrite) throw IllegalStateException("synthetic interrupted metadata write")
            this.envelope = envelope.copyOf()
        }

        fun copyState() = State(databaseExists, envelope?.copyOf())

        fun sameState(state: State): Boolean =
            databaseExists == state.databaseExists && when {
                envelope == null -> state.envelope == null
                state.envelope == null -> false
                else -> envelope!!.contentEquals(state.envelope)
            }

        data class State(val databaseExists: Boolean, val envelope: ByteArray?)
    }

    private class MemoryWrappingPort : KeystoreWrappingPort {
        @Volatile
        var present = false
        @Volatile
        var failLookup = false
        val createCount = AtomicInteger()
        private val wrappingKey: SecretKey = SecretKeySpec(ByteArray(32) { (it + 1).toByte() }, "AES")

        override fun lookup(): WrappingKeyLookup {
            if (failLookup) throw IllegalStateException("synthetic transient Keystore lookup failure")
            return if (present) WrappingKeyLookup.Present(wrappingKey) else WrappingKeyLookup.Missing
        }

        override fun createForFreshInitialization(): SecretKey {
            check(!present) { "fake refuses key replacement" }
            present = true
            createCount.incrementAndGet()
            return wrappingKey
        }

        override fun seal(key: SecretKey, plaintext: ByteArray, associatedData: ByteArray): SealedKey {
            val cipher = Cipher.getInstance("AES/GCM/NoPadding")
            cipher.init(Cipher.ENCRYPT_MODE, key)
            cipher.updateAAD(associatedData)
            return SealedKey(cipher.iv.copyOf(), cipher.doFinal(plaintext))
        }

        override fun open(key: SecretKey, sealed: SealedKey, associatedData: ByteArray): ByteArray {
            val cipher = Cipher.getInstance("AES/GCM/NoPadding")
            cipher.init(Cipher.DECRYPT_MODE, key, GCMParameterSpec(128, sealed.iv))
            cipher.updateAAD(associatedData)
            return cipher.doFinal(sealed.ciphertextAndTag)
        }
    }

    private inline fun <reified T : Throwable> assertFails(block: () -> Unit) {
        try {
            block()
            throw AssertionError("Expected ${T::class.java.simpleName}")
        } catch (failure: Throwable) {
            if (failure !is T) throw failure
        }
    }
}
