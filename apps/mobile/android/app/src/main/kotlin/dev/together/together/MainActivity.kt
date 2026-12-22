package dev.together.together

import dev.together.together.storage.AndroidDatabaseKeyVault
import dev.together.together.storage.DatabaseKeyFailure
import dev.together.together.notifications.AndroidReminderNotificationScheduler
import androidx.biometric.BiometricManager
import androidx.biometric.BiometricPrompt
import androidx.core.content.ContextCompat
import android.app.KeyguardManager
import android.app.Activity
import android.content.BroadcastReceiver
import android.content.Context
import android.content.IntentFilter
import android.os.Build
import android.provider.Settings
import android.Manifest
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.content.Intent
import android.net.Uri
import android.provider.CalendarContract
import java.util.GregorianCalendar
import java.util.TimeZone
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.EventChannel

class MainActivity : FlutterFragmentActivity() {
    private val productionVault by lazy { AndroidDatabaseKeyVault(applicationContext) }
    private var pendingCalendarDiscovery: MethodChannel.Result? = null
    private var pendingAuthentication: MethodChannel.Result? = null
    private var pendingBackupFile: MethodChannel.Result? = null
    private var pendingBackupBytes: ByteArray? = null
    private var pendingBackupSave = false
    private var pendingNotificationPermission: MethodChannel.Result? = null
    private var activityEventSink: EventChannel.EventSink? = null
    @Volatile private var deviceLockedSinceCheck = false
    private var screenReceiverRegistered = false
    private val screenReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            if (intent?.action == Intent.ACTION_SCREEN_OFF) deviceLockedSinceCheck = true
        }
    }

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        super.onCreate(savedInstanceState)
        window.addFlags(android.view.WindowManager.LayoutParams.FLAG_SECURE)
        val filter = IntentFilter(Intent.ACTION_SCREEN_OFF)
        if (Build.VERSION.SDK_INT >= 33) {
            registerReceiver(screenReceiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            @Suppress("DEPRECATION")
            registerReceiver(screenReceiver, filter)
        }
        screenReceiverRegistered = true
    }

    override fun onDestroy() {
        // Complete any in-flight platform request before the Flutter engine is
        // torn down so the Dart lock cannot remain indefinitely busy.
        finishAuthentication("cancelled")
        finishBackupFile(null, null)
        pendingNotificationPermission?.success("dismissed")
        pendingNotificationPermission = null
        if (screenReceiverRegistered) {
            unregisterReceiver(screenReceiver)
            screenReceiverRegistered = false
        }
        super.onDestroy()
    }

    override fun onUserInteraction() {
        super.onUserInteraction()
        activityEventSink?.success(null)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, APP_ACTIVITY_CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    activityEventSink = events
                }

                override fun onCancel(arguments: Any?) {
                    activityEventSink = null
                }
            })
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, APP_LOCK_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isDeviceSecure" -> result.success(
                        (getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager).isDeviceSecure,
                    )
                    "authenticate" -> beginAuthentication(result)
                    "consumeDeviceLock" -> {
                        val wasLocked = deviceLockedSinceCheck
                        deviceLockedSinceCheck = false
                        result.success(wasLocked)
                    }
                    "openSecuritySettings" -> {
                        startActivity(Intent(Settings.ACTION_SECURITY_SETTINGS))
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        val reminderNotificationScheduler =
            AndroidReminderNotificationScheduler(applicationContext)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            REMINDER_NOTIFICATIONS_CHANNEL,
        ).setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "consumeReconciliationRequest" -> result.success(
                        AndroidReminderNotificationScheduler.consumeReconciliationNeeded(
                            applicationContext,
                        ),
                    )
                    "permissionState" -> result.success(
                        reminderNotificationScheduler.permissionState(),
                    )
                    "notificationPermissionState" -> result.success(
                        notificationPermissionState(),
                    )
                    "requestNotificationPermission" ->
                        beginNotificationPermissionRequest(result)
                    "openNotificationSettings" -> {
                        openNotificationSettings()
                        result.success(true)
                    }
                    "schedule" -> {
                        val arguments = call.arguments as? Map<*, *>
                            ?: throw IllegalArgumentException("Invalid reminder request")
                        result.success(reminderNotificationScheduler.schedule(arguments))
                    }
                    "cancel" -> {
                        val arguments = call.arguments as? Map<*, *>
                            ?: throw IllegalArgumentException("Invalid cancellation request")
                        val notificationId = (arguments["notificationId"] as? Number)?.toInt()
                            ?: throw IllegalArgumentException("Invalid notification ID")
                        result.success(
                            if (reminderNotificationScheduler.cancel(notificationId)) {
                                "cancelled"
                            } else {
                                "failed"
                            },
                        )
                    }
                    else -> result.notImplemented()
                }
            } catch (_: Exception) {
                result.error(
                    "ReminderNotificationFailed",
                    "Reminder scheduling operation was not completed",
                    null,
                )
            }
        }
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
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BACKUP_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (pendingBackupFile != null) {
                    result.error("BackupBusy", "A backup document request is already active", null)
                    return@setMethodCallHandler
                }
                when (call.method) {
                    "saveBackup" -> {
                        val bytes = (call.arguments as? Map<*, *>)?.get("bytes") as? ByteArray
                        if (bytes == null || bytes.size > MAX_BACKUP_BYTES) {
                            result.error("InvalidBackup", "Backup file is invalid or too large", null)
                        } else {
                            pendingBackupBytes = bytes.copyOf()
                            pendingBackupSave = true
                            pendingBackupFile = result
                            val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                                addCategory(Intent.CATEGORY_OPENABLE)
                                type = "application/vnd.together.encrypted-backup"
                                putExtra(Intent.EXTRA_TITLE, "together-backup.together")
                            }
                            try {
                                @Suppress("DEPRECATION")
                                startActivityForResult(intent, BACKUP_DOCUMENT_REQUEST)
                            } catch (_: Exception) {
                                finishBackupFile(null, "BackupDestinationUnavailable")
                            }
                        }
                    }
                    "openBackup" -> {
                        pendingBackupSave = false
                        pendingBackupFile = result
                        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            // Local DocumentsProviders may not retain a custom
                            // MIME type for an unknown file extension. Accept
                            // any local document here; the archive header,
                            // authenticated decryption and schema are checked
                            // before any existing database can be changed.
                            type = "*/*"
                        }
                        try {
                            @Suppress("DEPRECATION")
                            startActivityForResult(intent, BACKUP_DOCUMENT_REQUEST)
                        } catch (_: Exception) {
                            finishBackupFile(null, "BackupSourceUnavailable")
                        }
                    }
                    else -> result.notImplemented()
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

    private fun beginAuthentication(result: MethodChannel.Result) {
        if (pendingAuthentication != null) {
            result.success("unavailable")
            return
        }
        val keyguard = getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager
        if (!keyguard.isDeviceSecure) {
            result.success("unavailable")
            return
        }
        pendingAuthentication = result
        try {
            val callback = object : BiometricPrompt.AuthenticationCallback() {
                override fun onAuthenticationSucceeded(authResult: BiometricPrompt.AuthenticationResult) {
                    finishAuthentication("success")
                }

                override fun onAuthenticationFailed() {
                    // Keep the system prompt active for another genuine attempt.
                }

                override fun onAuthenticationError(errorCode: Int, errString: CharSequence) {
                    if (errorCode == BiometricPrompt.ERROR_NEGATIVE_BUTTON && Build.VERSION.SDK_INT < 30) {
                        launchDeviceCredential()
                    } else if (errorCode == BiometricPrompt.ERROR_NO_BIOMETRICS ||
                        errorCode == BiometricPrompt.ERROR_HW_NOT_PRESENT ||
                        errorCode == BiometricPrompt.ERROR_HW_UNAVAILABLE
                    ) {
                        launchDeviceCredential()
                    } else {
                        finishAuthentication(
                            if (errorCode == BiometricPrompt.ERROR_USER_CANCELED ||
                                errorCode == BiometricPrompt.ERROR_CANCELED ||
                                errorCode == BiometricPrompt.ERROR_NEGATIVE_BUTTON
                            ) "cancelled" else "failed",
                        )
                    }
                }
            }
            val prompt = BiometricPrompt(this, ContextCompat.getMainExecutor(this), callback)
            val info = BiometricPrompt.PromptInfo.Builder()
                .setTitle("Unlock Together")
                .setSubtitle("Confirm your identity to view personal content")
                .apply {
                    if (Build.VERSION.SDK_INT >= 30) {
                        setAllowedAuthenticators(
                            BiometricManager.Authenticators.BIOMETRIC_STRONG or
                                BiometricManager.Authenticators.DEVICE_CREDENTIAL,
                        )
                    } else {
                        setAllowedAuthenticators(BiometricManager.Authenticators.BIOMETRIC_STRONG)
                        setNegativeButtonText("Use device screen lock")
                    }
                }
                .build()
            prompt.authenticate(info)
        } catch (_: Exception) {
            finishAuthentication("unavailable")
        }
    }

    private fun launchDeviceCredential() {
        val keyguard = getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager
        @Suppress("DEPRECATION")
        val intent = keyguard.createConfirmDeviceCredentialIntent(
            "Unlock Together",
            "Confirm your device screen lock to view personal content",
        )
        if (intent == null) {
            finishAuthentication("unavailable")
            return
        }
        try {
            @Suppress("DEPRECATION")
            startActivityForResult(intent, DEVICE_CREDENTIAL_REQUEST)
        } catch (_: Exception) {
            finishAuthentication("unavailable")
        }
    }

    @Deprecated("Legacy keyguard credential confirmation fallback")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == DEVICE_CREDENTIAL_REQUEST) {
            finishAuthentication(if (resultCode == Activity.RESULT_OK) "success" else "cancelled")
        } else if (requestCode == BACKUP_DOCUMENT_REQUEST) {
            if (resultCode != Activity.RESULT_OK || data?.data == null) {
                finishBackupFile(null, null)
            } else if (!isLocalBackupUri(data.data!!)) {
                finishBackupFile(null, "LocalBackupLocationRequired")
            } else if (pendingBackupSave) {
                saveBackupDocument(data.data!!)
            } else {
                readBackupDocument(data.data!!)
            }
        }
    }

    private fun isLocalBackupUri(uri: Uri): Boolean =
        uri.scheme == "content" && uri.authority in setOf(
            "com.android.externalstorage.documents",
            "com.android.providers.downloads.documents",
        )

    private fun saveBackupDocument(uri: Uri) {
        val bytes = pendingBackupBytes
        try {
            requireNotNull(bytes)
            require(bytes.size <= MAX_BACKUP_BYTES)
            contentResolver.openOutputStream(uri, "wt")?.use { output ->
                output.write(bytes)
                output.flush()
            } ?: error("Destination unavailable")
            finishBackupFile(true, null)
        } catch (_: Exception) {
            finishBackupFile(null, "BackupWriteFailed")
        } finally {
            bytes?.fill(0)
            pendingBackupBytes = null
        }
    }

    private fun readBackupDocument(uri: Uri) {
        try {
            val bytes = contentResolver.openInputStream(uri)?.use { input ->
                val output = java.io.ByteArrayOutputStream()
                val buffer = ByteArray(16 * 1024)
                var total = 0
                while (true) {
                    val count = input.read(buffer)
                    if (count < 0) break
                    total += count
                    require(total <= MAX_BACKUP_BYTES)
                    output.write(buffer, 0, count)
                }
                buffer.fill(0)
                output.toByteArray()
            } ?: error("Source unavailable")
            finishBackupFile(bytes, null)
            bytes.fill(0)
        } catch (_: Exception) {
            finishBackupFile(null, "BackupReadFailed")
        }
    }

    private fun finishBackupFile(value: Any?, errorCode: String?) {
        val pending = pendingBackupFile ?: return
        pendingBackupFile = null
        pendingBackupBytes?.fill(0)
        pendingBackupBytes = null
        if (errorCode == null) pending.success(value)
        else pending.error(errorCode, "The selected backup document could not be accessed", null)
    }

    private fun finishAuthentication(outcome: String) {
        val pending = pendingAuthentication ?: return
        pendingAuthentication = null
        pending.success(outcome)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == NOTIFICATION_PERMISSION_REQUEST) {
            val result = pendingNotificationPermission ?: return
            pendingNotificationPermission = null
            val outcome = when {
                grantResults.isEmpty() || permissions.isEmpty() -> "dismissed"
                grantResults[0] == PackageManager.PERMISSION_GRANTED -> "granted"
                else -> "denied"
            }
            notificationPermissionPreferences().edit()
                .putString(PERMISSION_LAST_OUTCOME, outcome)
                .apply()
            if (outcome == "granted") {
                notificationPermissionPreferences().edit()
                    .putBoolean(PERMISSION_PREVIOUSLY_GRANTED, true)
                    .apply()
            }
            result.success(outcome)
            return
        }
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

    private fun notificationPermissionPreferences() =
        getSharedPreferences(NOTIFICATION_PERMISSION_PREFERENCES, Context.MODE_PRIVATE)

    private fun notificationPermissionState(): String {
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as android.app.NotificationManager
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            return if (manager.areNotificationsEnabled()) "granted" else "disabled"
        }
        if (checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) ==
            PackageManager.PERMISSION_GRANTED
        ) {
            notificationPermissionPreferences().edit()
                .putBoolean(PERMISSION_PREVIOUSLY_GRANTED, true)
                .apply()
            return if (manager.areNotificationsEnabled()) "granted" else "disabled"
        }
        val preferences = notificationPermissionPreferences()
        if (preferences.getBoolean(PERMISSION_PREVIOUSLY_GRANTED, false)) return "revoked"
        return when (preferences.getString(PERMISSION_LAST_OUTCOME, null)) {
            "denied" -> "denied"
            "dismissed", "pending" -> "dismissed"
            else -> "notRequested"
        }
    }

    private fun beginNotificationPermissionRequest(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            result.success("settingsRequired")
            return
        }
        if (pendingNotificationPermission != null) {
            result.success("settingsRequired")
            return
        }
        when (notificationPermissionState()) {
            "granted" -> {
                result.success("granted")
                return
            }
            "denied", "dismissed", "revoked", "disabled" -> {
                result.success("settingsRequired")
                return
            }
        }
        pendingNotificationPermission = result
        notificationPermissionPreferences().edit()
            .putString(PERMISSION_LAST_OUTCOME, "pending")
            .apply()
        requestPermissions(
            arrayOf(Manifest.permission.POST_NOTIFICATIONS),
            NOTIFICATION_PERMISSION_REQUEST,
        )
    }

    private fun openNotificationSettings() {
        val intent = Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
            putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
        }
        try {
            startActivity(intent)
        } catch (_: Exception) {
            startActivity(
                Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
                    .setData(Uri.parse("package:$packageName")),
            )
        }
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
        const val APP_LOCK_CHANNEL = "dev.together.together/app_lock_v1"
        const val APP_ACTIVITY_CHANNEL = "dev.together.together/app_activity_v1"
        const val REMINDER_NOTIFICATIONS_CHANNEL =
            "dev.together.together/reminder_notifications_v1"
        const val NOTIFICATION_PERMISSION_REQUEST = 7315
        const val NOTIFICATION_PERMISSION_PREFERENCES = "notification_permission_state"
        const val PERMISSION_PREVIOUSLY_GRANTED = "previously_granted"
        const val PERMISSION_LAST_OUTCOME = "last_outcome"
        const val DEVICE_CREDENTIAL_REQUEST = 7313
        const val BACKUP_CHANNEL = "dev.together.together/backup_v1"
        const val BACKUP_DOCUMENT_REQUEST = 7314
        const val MAX_BACKUP_BYTES = 134217728
    }
}
