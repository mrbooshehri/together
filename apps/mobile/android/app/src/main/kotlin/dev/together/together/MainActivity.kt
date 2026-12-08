package dev.together.together

import dev.together.together.storage.AndroidDatabaseKeyVault
import dev.together.together.storage.DatabaseKeyFailure
import android.content.pm.ApplicationInfo
import android.content.Intent
import java.util.GregorianCalendar
import java.util.TimeZone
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
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ACTION_TIME_CHANNEL)
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "currentTimeZoneId" -> result.success(TimeZone.getDefault().id)
                        "localDateTimeForInstant" -> {
                            val arguments = call.arguments as? Map<*, *>
                                ?: throw IllegalArgumentException("Invalid date-time request")
                            val instantMicros = (arguments["instantMicros"] as? Number)?.toLong()
                                ?: throw IllegalArgumentException("Invalid action instant")
                            val timeZoneId = arguments["timeZoneId"] as? String
                                ?: throw IllegalArgumentException("Invalid time-zone identifier")
                            require(TimeZone.getAvailableIDs().contains(timeZoneId)) {
                                "The original time-zone identifier is unavailable"
                            }
                            val calendar = GregorianCalendar(TimeZone.getTimeZone(timeZoneId))
                            calendar.timeInMillis = Math.floorDiv(instantMicros, 1_000L)
                            result.success(
                                mapOf(
                                    "year" to calendar.get(GregorianCalendar.YEAR),
                                    "month" to calendar.get(GregorianCalendar.MONTH) + 1,
                                    "day" to calendar.get(GregorianCalendar.DAY_OF_MONTH),
                                    "hour" to calendar.get(GregorianCalendar.HOUR_OF_DAY),
                                    "minute" to calendar.get(GregorianCalendar.MINUTE),
                                ),
                            )
                        }
                        else -> result.notImplemented()
                    }
                } catch (_: Exception) {
                    result.error(
                        "ActionTimeZoneUnavailable",
                        "The device time zone could not be resolved",
                        null,
                    )
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, MESSAGE_SHARING_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method != "shareText") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val text = (call.arguments as? Map<*, *>)?.get("text") as? String
                if (text == null) {
                    result.error("InvalidShareText", "Message text is required", null)
                    return@setMethodCallHandler
                }
                val intent = Intent(Intent.ACTION_SEND).apply {
                    type = "text/plain"
                    putExtra(Intent.EXTRA_TEXT, text)
                }
                startActivity(Intent.createChooser(intent, null))
                result.success(null)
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
        const val ACTION_TIME_CHANNEL = "dev.together.together/action_time_v1"
        const val MESSAGE_SHARING_CHANNEL = "dev.together.together/message_sharing_v1"
    }
}
