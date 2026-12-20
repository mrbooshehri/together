package dev.together.together.storage

import android.util.AtomicFile
import androidx.test.platform.app.InstrumentationRegistry
import androidx.test.runner.AndroidJUnit4
import java.io.File
import java.io.FileNotFoundException
import java.security.KeyStore
import java.security.SecureRandom
import java.util.UUID
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith

/** Runtime smoke uses isolated synthetic files and a per-test Android Keystore alias. */
@RunWith(AndroidJUnit4::class)
class DatabaseKeyEnvelopeInstrumentedTest {
    @Test
    fun unfinishedAtomicFileWriteRestoresPreviousCommittedEnvelope() {
        val context = InstrumentationRegistry.getInstrumentation().targetContext
        val suffix = UUID.randomUUID().toString()
        val directory = File(context.noBackupFilesDir, "together/c2-test/$suffix")
        val envelopeFile = File(directory, "key-envelope.bin")
        val previousEnvelope = "synthetic-previous-envelope".toByteArray()
        val partialEnvelope = "synthetic-partial-envelope".toByteArray()
        val nextEnvelope = "synthetic-next-envelope".toByteArray()

        try {
            val atomic = AtomicFile(envelopeFile)
            val initial = atomic.startWrite()
            initial.write(previousEnvelope)
            atomic.finishWrite(initial)

            // Leave AtomicFile's recovery state exactly where a writer can be
            // interrupted after descriptor sync but before finishWrite().
            val interrupted = AtomicFile(envelopeFile).startWrite()
            interrupted.write(partialEnvelope)
            interrupted.fd.sync()
            interrupted.close()

            val restored = AtomicFile(envelopeFile).openRead().use { it.readBytes() }
            assertTrue(previousEnvelope.contentEquals(restored))
            assertFalse(File("${envelopeFile.path}.bak").exists())
            assertFalse(File("${envelopeFile.path}.new").exists())

            val committed = AtomicFile(envelopeFile).startWrite()
            committed.write(nextEnvelope)
            AtomicFile(envelopeFile).finishWrite(committed)
            val committedBytes = AtomicFile(envelopeFile).openRead().use { it.readBytes() }
            assertTrue(nextEnvelope.contentEquals(committedBytes))

            val freshEnvelope = File(directory, "fresh-envelope.bin")
            val freshAtomic = AtomicFile(freshEnvelope)
            val interruptedFresh = freshAtomic.startWrite()
            interruptedFresh.write(partialEnvelope)
            interruptedFresh.fd.sync()
            interruptedFresh.close()
            assertFalse(freshEnvelope.exists())
            try {
                AtomicFile(freshEnvelope).openRead().close()
                throw AssertionError("An unfinished first write must not become readable")
            } catch (_: FileNotFoundException) {
                // No committed metadata exists, so the partial file is ignored.
            }
        } finally {
            directory.deleteRecursively()
        }
    }

    @Test
    fun keystoreRoundTripAndMissingAliasPreserveArtifacts() {
        val context = InstrumentationRegistry.getInstrumentation().targetContext
        val suffix = UUID.randomUUID().toString()
        val directory = File(context.noBackupFilesDir, "together/c2-test/$suffix")
        val databaseMarker = File(directory, "synthetic-database.marker")
        val envelopeFile = File(directory, "key-envelope.bin")
        val alias = "${context.packageName}.together.c2test.$suffix"
        val manager = manager(context.packageName, alias, directory, envelopeFile, databaseMarker)
        val replayedState = envelopeFile.parentFile!!.resolve("initialization-state")

        try {
            assertTrue(context.noBackupFilesDir.canonicalPath.let { base ->
                envelopeFile.canonicalPath.startsWith(base + java.io.File.separator)
            })

            val created = manager.initializeFresh()
            val originalKey = created.useBytes { it.copyOf() }
            created.close()
            assertEquals(32, originalKey.size)
            assertTrue(envelopeFile.isFile)
            assertFalse(databaseMarker.exists())
            val envelopeBeforeReplay = envelopeFile.readBytes()
            // Simulate a replayed KEY_READY sidecar. Production code has no such state file and
            // must not interpret a marker as authority to create a database.
            replayedState.writeText("KEY_READY\n${"a".repeat(64)}")
            val replayBytes = replayedState.readBytes()
            try {
                manager.loadExisting().close()
                throw AssertionError("A replayed KEY_READY marker must not authorize database creation")
            } catch (_: InconsistentKeyArtifacts) {
                // Expected while the database file is absent.
            }
            try {
                manager.initializeFresh().close()
                throw AssertionError("A replayed KEY_READY marker must not authorize fresh initialization")
            } catch (_: InconsistentKeyArtifacts) {
                // Existing envelope blocks the fresh-install path too.
            }
            assertFalse(databaseMarker.exists())
            assertTrue(envelopeBeforeReplay.contentEquals(envelopeFile.readBytes()))
            assertTrue(replayBytes.contentEquals(replayedState.readBytes()))

            databaseMarker.parentFile?.mkdirs()
            databaseMarker.writeBytes("synthetic encrypted database marker".toByteArray())
            val databaseBefore = databaseMarker.readBytes()
            val envelopeBefore = envelopeFile.readBytes()

            // A new vault instance represents process recreation; its only key source is Keystore.
            val restartedManager = manager(
                context.packageName,
                alias,
                directory,
                envelopeFile,
                databaseMarker,
            )
            val reopened = restartedManager.loadExisting()
            reopened.useBytes { assertTrue(originalKey.contentEquals(it)) }
            reopened.close()

            val keyStore = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
            keyStore.deleteEntry(alias)
            try {
                restartedManager.loadExisting().close()
                throw AssertionError("Missing Keystore alias must fail closed")
            } catch (_: MissingWrappingKey) {
                // Expected, and no stored artifact may be changed.
            }
            assertTrue(envelopeBefore.contentEquals(envelopeFile.readBytes()))
            assertTrue(databaseBefore.contentEquals(databaseMarker.readBytes()))
            assertTrue(replayBytes.contentEquals(replayedState.readBytes()))
            originalKey.fill(0)
        } finally {
            val keyStore = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
            if (keyStore.containsAlias(alias)) keyStore.deleteEntry(alias)
            envelopeFile.parentFile?.deleteRecursively()
        }
    }

    @Test
    fun malformedEnvelopeFailsWithoutChangingSyntheticDatabase() {
        val context = InstrumentationRegistry.getInstrumentation().targetContext
        val suffix = UUID.randomUUID().toString()
        val directory = File(context.noBackupFilesDir, "together/c2-test/$suffix")
        val databaseMarker = File(directory, "synthetic-database.marker")
        val envelopeFile = File(directory, "key-envelope.bin")
        val alias = "${context.packageName}.together.c2test.$suffix"
        val manager = manager(context.packageName, alias, directory, envelopeFile, databaseMarker)

        try {
            manager.initializeFresh().close()
            databaseMarker.parentFile?.mkdirs()
            databaseMarker.writeBytes("synthetic database marker".toByteArray())
            val databaseBefore = databaseMarker.readBytes()
            val envelopeBefore = envelopeFile.readBytes()
            envelopeBefore[envelopeBefore.lastIndex] =
                (envelopeBefore.last().toInt() xor 0x40).toByte()
            envelopeFile.writeBytes(envelopeBefore)
            val malformedBefore = envelopeFile.readBytes()

            try {
                manager.loadExisting().close()
                throw AssertionError("Tampered envelope must fail authentication")
            } catch (_: EnvelopeAuthenticationFailure) {
                // Expected; preserve both synthetic files.
            }
            assertTrue(malformedBefore.contentEquals(envelopeFile.readBytes()))
            assertTrue(databaseBefore.contentEquals(databaseMarker.readBytes()))
        } finally {
            val keyStore = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
            if (keyStore.containsAlias(alias)) keyStore.deleteEntry(alias)
            envelopeFile.parentFile?.deleteRecursively()
        }
    }

    private fun manager(
        packageName: String,
        alias: String,
        directory: File,
        envelopeFile: File,
        databaseFile: File,
    ) = DatabaseKeyEnvelopeManager(
        artifacts = AtomicFileKeyEnvelopeArtifacts(directory, envelopeFile, databaseFile),
        keystore = AndroidKeystoreWrappingPort(alias),
        packageName = packageName,
        keyAlias = alias,
        coordinationKey = "${databaseFile.absolutePath}\u0000$alias",
        random = SecureRandom(),
    )
}
