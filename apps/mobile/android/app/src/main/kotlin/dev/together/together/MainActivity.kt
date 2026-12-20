package dev.together.together

import dev.together.together.storage.AndroidDatabaseKeyVault
import dev.together.together.storage.DatabaseKeyFailure
import android.Manifest
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.content.Intent
import android.provider.CalendarContract
import java.util.GregorianCalendar
import java.util.TimeZone
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val productionVault by lazy { AndroidDatabaseKeyVault(applicationContext) }
    private var pendingCalendarDiscovery: MethodChannel.Result? = null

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
                        "leaveSyntheticEnvelopeWriteAt" -> {
                            requireDebugSyntheticNamespace(namespace)
                            val stage = (call.arguments as? Map<*, *>)?.get("stage") as? String
                                ?: throw IllegalArgumentException("Invalid synthetic interruption stage")
                            AndroidDatabaseKeyVault(applicationContext, namespace!!)
                                .leaveSyntheticEnvelopeWriteAt(stage)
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
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CALENDAR_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "hasReadPermission" -> result.success(hasCalendarReadPermission())
                    "discoverCalendars" -> discoverCalendars(result)
                    "queryEvents" -> queryCalendarEvents(call.arguments, result)
                    else -> result.notImplemented()
                }
            }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != CALENDAR_PERMISSION_REQUEST) return
        val pending = pendingCalendarDiscovery ?: return
        pendingCalendarDiscovery = null
        if (grantResults.firstOrNull() != PackageManager.PERMISSION_GRANTED) {
            pending.success(mapOf("granted" to false, "calendars" to emptyList<Map<String, Any>>()))
            return
        }
        queryCalendars(pending)
    }

    private fun hasCalendarReadPermission(): Boolean =
        checkSelfPermission(Manifest.permission.READ_CALENDAR) == PackageManager.PERMISSION_GRANTED

    private fun discoverCalendars(result: MethodChannel.Result) {
        if (hasCalendarReadPermission()) {
            queryCalendars(result)
            return
        }
        if (pendingCalendarDiscovery != null) {
            result.error("CalendarPermissionRequestPending", "Calendar access request is already in progress", null)
            return
        }
        pendingCalendarDiscovery = result
        requestPermissions(arrayOf(Manifest.permission.READ_CALENDAR), CALENDAR_PERMISSION_REQUEST)
    }

    private fun queryCalendars(result: MethodChannel.Result) {
        Thread {
            try {
                val projection = arrayOf(
                    CalendarContract.Calendars._ID,
                    CalendarContract.Calendars.CALENDAR_DISPLAY_NAME,
                    CalendarContract.Calendars.ACCOUNT_TYPE,
                    CalendarContract.Calendars.CALENDAR_ACCESS_LEVEL,
                    CalendarContract.Calendars.VISIBLE,
                )
                val calendars = mutableListOf<Map<String, Any>>()
                contentResolver.query(
                    CalendarContract.Calendars.CONTENT_URI,
                    projection,
                    "${CalendarContract.Calendars.VISIBLE} = ? AND ${CalendarContract.Calendars.CALENDAR_ACCESS_LEVEL} >= ?",
                    arrayOf("1", CalendarContract.Calendars.CAL_ACCESS_READ.toString()),
                    "${CalendarContract.Calendars.CALENDAR_DISPLAY_NAME} COLLATE NOCASE ASC",
                )?.use { cursor ->
                    val idColumn = cursor.getColumnIndexOrThrow(CalendarContract.Calendars._ID)
                    val nameColumn = cursor.getColumnIndexOrThrow(CalendarContract.Calendars.CALENDAR_DISPLAY_NAME)
                    val typeColumn = cursor.getColumnIndexOrThrow(CalendarContract.Calendars.ACCOUNT_TYPE)
                    while (cursor.moveToNext()) {
                        val name = cursor.getString(nameColumn)?.trim().orEmpty()
                        if (name.isEmpty()) continue
                        calendars.add(
                            mapOf(
                                "calendarId" to cursor.getLong(idColumn).toString(),
                                "displayName" to name,
                                "accountType" to cursor.getString(typeColumn).orEmpty(),
                            ),
                        )
                    }
                }
                runOnUiThread {
                    result.success(mapOf("granted" to true, "calendars" to calendars))
                }
            } catch (_: SecurityException) {
                runOnUiThread { result.success(mapOf("granted" to false, "calendars" to emptyList<Map<String, Any>>())) }
            } catch (_: Exception) {
                runOnUiThread {
                    result.error("CalendarDiscoveryFailed", "Device calendars could not be read", null)
                }
            }
        }.start()
    }

    private fun queryCalendarEvents(arguments: Any?, result: MethodChannel.Result) {
        if (!hasCalendarReadPermission()) {
            result.success(mapOf("granted" to false, "events" to emptyList<Map<String, Any>>()))
            return
        }
        val request = arguments as? Map<*, *>
        val rawIds = request?.get("calendarIds") as? List<*>
        val calendarIds = rawIds?.mapNotNull { it as? String }?.distinct().orEmpty()
        val startMillis = (request?.get("startMillis") as? Number)?.toLong()
        val endMillis = (request?.get("endMillis") as? Number)?.toLong()
        if (calendarIds.isEmpty() || calendarIds.size > 20 ||
            calendarIds.any { !it.matches(Regex("[0-9]+")) } ||
            startMillis == null || endMillis == null || endMillis <= startMillis ||
            endMillis - startMillis > 366L * 24L * 60L * 60L * 1000L
        ) {
            result.error("InvalidCalendarEventQuery", "Calendar event query range is invalid", null)
            return
        }
        Thread {
            try {
                val uri = CalendarContract.Instances.CONTENT_URI.buildUpon()
                    .appendPath(startMillis.toString())
                    .appendPath(endMillis.toString())
                    .build()
                val placeholders = calendarIds.joinToString(",") { "?" }
                val projection = arrayOf(
                    CalendarContract.Instances.EVENT_ID,
                    CalendarContract.Instances.CALENDAR_ID,
                    CalendarContract.Instances.TITLE,
                    CalendarContract.Instances.BEGIN,
                    CalendarContract.Instances.END,
                    CalendarContract.Instances.ALL_DAY,
                    CalendarContract.Instances.EVENT_TIMEZONE,
                    CalendarContract.Instances.ORIGINAL_INSTANCE_TIME,
                )
                val events = mutableListOf<Map<String, Any>>()
                contentResolver.query(
                    uri,
                    projection,
                    "${CalendarContract.Instances.CALENDAR_ID} IN ($placeholders)",
                    calendarIds.toTypedArray(),
                    "${CalendarContract.Instances.BEGIN} ASC",
                )?.use { cursor ->
                    val eventIdColumn = cursor.getColumnIndexOrThrow(CalendarContract.Instances.EVENT_ID)
                    val calendarIdColumn = cursor.getColumnIndexOrThrow(CalendarContract.Instances.CALENDAR_ID)
                    val titleColumn = cursor.getColumnIndexOrThrow(CalendarContract.Instances.TITLE)
                    val beginColumn = cursor.getColumnIndexOrThrow(CalendarContract.Instances.BEGIN)
                    val endColumn = cursor.getColumnIndexOrThrow(CalendarContract.Instances.END)
                    val allDayColumn = cursor.getColumnIndexOrThrow(CalendarContract.Instances.ALL_DAY)
                    val zoneColumn = cursor.getColumnIndexOrThrow(CalendarContract.Instances.EVENT_TIMEZONE)
                    val originalColumn = cursor.getColumnIndexOrThrow(CalendarContract.Instances.ORIGINAL_INSTANCE_TIME)
                    while (cursor.moveToNext()) {
                        val title = cursor.getString(titleColumn)?.trim().orEmpty()
                        val begin = cursor.getLong(beginColumn)
                        val end = cursor.getLong(endColumn)
                        if (title.isEmpty() || end <= begin) continue
                        val eventId = cursor.getLong(eventIdColumn).toString()
                        val calendarId = cursor.getLong(calendarIdColumn).toString()
                        val originalInstance = cursor.getLong(originalColumn)
                        events.add(
                            mapOf(
                                "eventId" to eventId,
                                "calendarId" to calendarId,
                                "occurrenceKey" to (if (originalInstance > 0) originalInstance else begin).toString(),
                                "title" to title,
                                "startMillis" to begin,
                                "endMillis" to end,
                                "allDay" to (cursor.getInt(allDayColumn) != 0),
                                "timeZoneId" to cursor.getString(zoneColumn).orEmpty(),
                            ),
                        )
                        if (events.size >= 500) break
                    }
                }
                runOnUiThread { result.success(mapOf("granted" to true, "events" to events)) }
            } catch (_: SecurityException) {
                runOnUiThread { result.success(mapOf("granted" to false, "events" to emptyList<Map<String, Any>>())) }
            } catch (_: Exception) {
                runOnUiThread {
                    result.error("CalendarEventQueryFailed", "Device calendar events could not be read", null)
                }
            }
        }.start()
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
        const val CALENDAR_CHANNEL = "dev.together.together/calendar_v1"
        const val CALENDAR_PERMISSION_REQUEST = 7312
    }
}
