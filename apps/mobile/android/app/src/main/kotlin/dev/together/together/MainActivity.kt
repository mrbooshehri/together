package dev.together.together

import dev.together.together.storage.AndroidDatabaseKeyVault
import dev.together.together.storage.DatabaseKeyFailure
import android.content.pm.ApplicationInfo
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val productionVault by lazy { AndroidDatabaseKeyVault(applicationContext) }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, KEY_VAULT_CHANNEL)
            .setMethodCallHandler { call, result ->
                try {
                    val namespace = (call.arguments as? Map<*, *>)?.get("namespace") as? String
                    when (call.method) {
                        "initializeFreshKey", "retrieveExistingKey" -> {
                            val vault = vaultFor(namespace)
                            val material = if (call.method == "initializeFreshKey") {
                                vault.initializeFreshKey()
                            } else {
                                vault.retrieveKeyForExistingDatabase()
                            }
                            material.use { keyMaterial ->
                                val copy = keyMaterial.useBytes { it.copyOf() }
                                try {
                                    // MethodChannel encodes the result synchronously. Clear our
                                    // transfer buffer immediately after handing it to the codec.
                                    result.success(
                                        mapOf(
                                            "databasePath" to vault.databaseFileForStorageLifecycle().absolutePath,
                                            "key" to copy,
                                        ),
                                    )
                                } finally {
                                    copy.fill(0)
                                }
                            }
                        }
                        "cleanupSynthetic" -> {
                            requireDebugSyntheticNamespace(namespace)
                            AndroidDatabaseKeyVault(applicationContext, namespace!!)
                                .cleanupSyntheticNamespace()
                            result.success(null)
                        }
                        "deleteSyntheticDatabaseOnly" -> {
                            requireDebugSyntheticNamespace(namespace)
                            AndroidDatabaseKeyVault(applicationContext, namespace!!)
                                .deleteSyntheticDatabaseOnly()
                            result.success(null)
                        }
                        "deleteSyntheticEnvelopeOnly" -> {
                            requireDebugSyntheticNamespace(namespace)
                            AndroidDatabaseKeyVault(applicationContext, namespace!!)
                                .deleteSyntheticEnvelopeOnly()
                            result.success(null)
                        }
                        "deleteSyntheticWrappingAliasOnly" -> {
                            requireDebugSyntheticNamespace(namespace)
                            AndroidDatabaseKeyVault(applicationContext, namespace!!)
                                .deleteSyntheticWrappingAliasOnly()
                            result.success(null)
                        }
                        "malformSyntheticEnvelope" -> {
                            requireDebugSyntheticNamespace(namespace)
                            AndroidDatabaseKeyVault(applicationContext, namespace!!)
                                .malformSyntheticEnvelope()
                            result.success(null)
                        }
                        else -> result.notImplemented()
                    }
                } catch (failure: DatabaseKeyFailure) {
                    result.error(failure.javaClass.simpleName, failure.message, null)
                } catch (_: Exception) {
                    result.error("DatabaseKeyVaultOperationFailure", "Encrypted storage operation failed", null)
                }
            }
    }

    private fun vaultFor(namespace: String?): AndroidDatabaseKeyVault {
        if (namespace == null) return productionVault
        requireDebugSyntheticNamespace(namespace)
        return AndroidDatabaseKeyVault(applicationContext, namespace)
    }

    private fun requireDebugSyntheticNamespace(namespace: String?) {
        check(applicationContext.applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE != 0) {
            "Synthetic storage operations are debug-only"
        }
        requireNotNull(namespace)
        require(namespace.matches(Regex("^c3-test-[a-zA-Z0-9-]{1,48}$")))
    }

    private companion object {
        const val KEY_VAULT_CHANNEL = "dev.together.together/database_key_v1"
    }
}
