package dev.together.together.notifications

import android.Manifest
import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build

internal class AndroidReminderNotificationScheduler(private val context: Context) {
    fun permissionState(): String {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) return "denied"
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (!manager.areNotificationsEnabled()) return "disabled"
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = manager.getNotificationChannel(CHANNEL_ID)
            if (channel?.importance == NotificationManager.IMPORTANCE_NONE) return "disabled"
        }
        return "granted"
    }

    fun schedule(arguments: Map<*, *>): String {
        if (permissionState() != "granted") return "unavailable"
        val notificationId = arguments.int("notificationId") ?: return "failed"
        val year = arguments.int("year") ?: return "failed"
        val month = arguments.int("month") ?: return "failed"
        val day = arguments.int("day") ?: return "failed"
        val hour = arguments.int("hour") ?: return "failed"
        val minute = arguments.int("minute") ?: return "failed"
        val zoneId = arguments.string("timeZoneId") ?: return "failed"
        if (notificationId <= 0) return "failed"
        val triggerAtMillis = LocalReminderTimeResolver.resolve(
            year,
            month,
            day,
            hour,
            minute,
            zoneId,
        ) ?: return "failed"
        if (triggerAtMillis <= System.currentTimeMillis()) return "unavailable"

        ensureChannel()
        val alarm = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        // A 10-minute window is explicitly inexact and does not require the
        // exact-alarm special access available on newer Android versions.
        alarm.setWindow(
            AlarmManager.RTC_WAKEUP,
            triggerAtMillis,
            INEXACT_WINDOW_MILLIS,
            pendingIntent(notificationId, PendingIntent.FLAG_UPDATE_CURRENT),
        )
        return "scheduled"
    }

    fun cancel(notificationId: Int): Boolean {
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val alarm = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val pending = PendingIntent.getBroadcast(
            context,
            notificationId,
            Intent(context, ReminderNotificationReceiver::class.java).apply {
                data = Uri.parse("together-reminder://notification/$notificationId")
            },
            PendingIntent.FLAG_NO_CREATE or immutableFlag(),
        )
        if (pending != null) {
            alarm.cancel(pending)
            pending.cancel()
        }
        manager.cancel(notificationId)
        return true
    }

    private fun pendingIntent(
        notificationId: Int,
        baseFlags: Int,
    ): PendingIntent {
        val intent = Intent(context, ReminderNotificationReceiver::class.java).apply {
            data = Uri.parse("together-reminder://notification/$notificationId")
            putExtra(EXTRA_NOTIFICATION_ID, notificationId)
        }
        return PendingIntent.getBroadcast(
            context,
            notificationId,
            intent,
            baseFlags or immutableFlag(),
        )
    }

    private fun ensureChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (manager.getNotificationChannel(CHANNEL_ID) != null) return
        manager.createNotificationChannel(
            NotificationChannel(
                CHANNEL_ID,
                "Together reminders",
                NotificationManager.IMPORTANCE_DEFAULT,
            ).apply {
                description = "Discreet reminders from Together"
                lockscreenVisibility = Notification.VISIBILITY_PRIVATE
                setShowBadge(false)
            },
        )
    }

    private fun immutableFlag(): Int =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) PendingIntent.FLAG_IMMUTABLE else 0

    private fun Map<*, *>.string(key: String): String? = this[key] as? String
    private fun Map<*, *>.int(key: String): Int? = (this[key] as? Number)?.toInt()

    companion object {
        const val CHANNEL_ID = "together_reminders_v1"
        const val EXTRA_NOTIFICATION_ID = "notification_id"
        private const val INEXACT_WINDOW_MILLIS = 10 * 60 * 1000L
        private const val LIFECYCLE_PREFS = "reminder_lifecycle"
        private const val RECONCILE_NEEDED = "reconcile_needed"

        fun markReconciliationNeeded(context: Context) {
            // This flag is non-personal process metadata only. It never stores
            // an occurrence ID, date, time or reminder payload.
            context.getSharedPreferences(LIFECYCLE_PREFS, Context.MODE_PRIVATE)
                .edit()
                .putBoolean(RECONCILE_NEEDED, true)
                .apply()
        }

        fun consumeReconciliationNeeded(context: Context): Boolean {
            val preferences = context.getSharedPreferences(LIFECYCLE_PREFS, Context.MODE_PRIVATE)
            val value = preferences.getBoolean(RECONCILE_NEEDED, false)
            preferences.edit().remove(RECONCILE_NEEDED).apply()
            return value
        }
    }
}
