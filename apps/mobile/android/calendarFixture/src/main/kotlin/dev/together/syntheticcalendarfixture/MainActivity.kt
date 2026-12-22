package dev.together.syntheticcalendarfixture

import android.Manifest
import android.app.Activity
import android.content.ContentUris
import android.content.ContentValues
import android.content.pm.PackageManager
import android.graphics.Color
import android.os.Bundle
import android.provider.CalendarContract
import android.view.Gravity
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import java.util.Calendar
import java.util.Locale
import java.util.TimeZone

class MainActivity : Activity() {
    private lateinit var status: TextView
    private val preferences by lazy {
        getSharedPreferences("synthetic_calendar_fixture", MODE_PRIVATE)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        buildScreen()
        showStoredState()
    }

    private fun buildScreen() {
        val content = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            setPadding(32, 48, 32, 32)
        }
        content.addView(TextView(this).apply {
            text = "Synthetic Calendar Provider fixture"
            textSize = 22f
            setTextColor(Color.BLACK)
        })
        content.addView(TextView(this).apply {
            text = "This test-only app creates one local calendar and two fabricated events. It does not connect an account or inspect other calendars."
            textSize = 16f
            setPadding(0, 20, 0, 24)
        })
        status = TextView(this).apply {
            textSize = 15f
            setPadding(0, 0, 0, 20)
        }
        content.addView(status)
        content.addView(Button(this).apply {
            text = "Create synthetic calendar and events"
            setOnClickListener { ensurePermissionsThenCreate() }
        })
        content.addView(Button(this).apply {
            text = "Clean only this synthetic fixture"
            setOnClickListener { cleanupFixture() }
        })
        setContentView(content)
    }

    private fun ensurePermissionsThenCreate() {
        val required = arrayOf(
            Manifest.permission.READ_CALENDAR,
            Manifest.permission.WRITE_CALENDAR,
        )
        if (required.all { checkSelfPermission(it) == PackageManager.PERMISSION_GRANTED }) {
            createFixture()
        } else {
            requestPermissions(required, PERMISSION_REQUEST)
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != PERMISSION_REQUEST) return
        val allowed = permissions.isNotEmpty() && permissions.indices.all { index ->
            grantResults.getOrNull(index) == PackageManager.PERMISSION_GRANTED
        }
        status.text = if (allowed) {
            "Calendar access granted for this isolated fixture. Tap Create to add the fabricated records."
        } else {
            "Calendar permission was not granted. No fixture records were created."
        }
    }

    private fun createFixture() {
        try {
            val existingCalendarId = preferences.getLong(KEY_CALENDAR_ID, NO_ID)
            if (existingCalendarId != NO_ID && !removeTrackedFixture()) {
                status.text = "The previous fixture could not be verified and removed. No new calendar was created."
                return
            }

            val calendarValues = ContentValues().apply {
                put(CalendarContract.Calendars.ACCOUNT_NAME, ACCOUNT_NAME)
                put(CalendarContract.Calendars.ACCOUNT_TYPE, CalendarContract.ACCOUNT_TYPE_LOCAL)
                put(CalendarContract.Calendars.NAME, CALENDAR_NAME)
                put(CalendarContract.Calendars.CALENDAR_DISPLAY_NAME, CALENDAR_DISPLAY_NAME)
                put(CalendarContract.Calendars.CALENDAR_COLOR, Color.rgb(85, 125, 95))
                put(CalendarContract.Calendars.CALENDAR_ACCESS_LEVEL, CalendarContract.Calendars.CAL_ACCESS_OWNER)
                put(CalendarContract.Calendars.OWNER_ACCOUNT, ACCOUNT_NAME)
                put(CalendarContract.Calendars.CALENDAR_TIME_ZONE, "UTC")
                put(CalendarContract.Calendars.SYNC_EVENTS, 0)
                put(CalendarContract.Calendars.VISIBLE, 1)
            }
            val calendarUri = syncAdapterUri(CalendarContract.Calendars.CONTENT_URI)
            val insertedCalendar = contentResolver.insert(calendarUri, calendarValues)
                ?: error("Calendar Provider did not create the synthetic calendar")
            val calendarId = insertedCalendar.lastPathSegment?.toLongOrNull()
                ?: error("Calendar Provider returned an invalid synthetic calendar ID")
            preferences.edit().putLong(KEY_CALENDAR_ID, calendarId).apply()

            val timedDate = Calendar.getInstance().apply { add(Calendar.DAY_OF_YEAR, 2) }
            val timedStart = Calendar.getInstance(timedDate.timeZone).apply {
                timeInMillis = timedDate.timeInMillis
                set(Calendar.HOUR_OF_DAY, 10)
                set(Calendar.MINUTE, 0)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
            }
            val timedEnd = (timedStart.clone() as Calendar).apply { add(Calendar.HOUR_OF_DAY, 1) }
            val timedEventId = insertEvent(
                calendarId = calendarId,
                title = TIMED_EVENT_TITLE,
                startMillis = timedStart.timeInMillis,
                endMillis = timedEnd.timeInMillis,
                allDay = false,
                timeZone = TimeZone.getDefault().id,
            )
            preferences.edit().putLong(KEY_TIMED_EVENT_ID, timedEventId).apply()

            val allDayLocalDate = Calendar.getInstance().apply { add(Calendar.DAY_OF_YEAR, 3) }
            val allDayStart = Calendar.getInstance(TimeZone.getTimeZone("UTC"), Locale.US).apply {
                clear()
                set(allDayLocalDate.get(Calendar.YEAR), allDayLocalDate.get(Calendar.MONTH), allDayLocalDate.get(Calendar.DAY_OF_MONTH))
            }
            val allDayEnd = (allDayStart.clone() as Calendar).apply { add(Calendar.DAY_OF_YEAR, 1) }
            val allDayEventId = insertEvent(
                calendarId = calendarId,
                title = ALL_DAY_EVENT_TITLE,
                startMillis = allDayStart.timeInMillis,
                endMillis = allDayEnd.timeInMillis,
                allDay = true,
                timeZone = "UTC",
            )

            preferences.edit()
                .putLong(KEY_ALL_DAY_EVENT_ID, allDayEventId)
                .apply()
            status.text = "Created $CALENDAR_DISPLAY_NAME with one timed event on ${dateText(timedDate)} and one all-day event on ${dateText(allDayLocalDate)}."
        } catch (_: SecurityException) {
            status.text = "Calendar permission is required. No personal calendar data was read."
        } catch (error: Exception) {
            status.text = "Synthetic fixture creation failed (${error.javaClass.simpleName})."
        }
    }

    private fun insertEvent(
        calendarId: Long,
        title: String,
        startMillis: Long,
        endMillis: Long,
        allDay: Boolean,
        timeZone: String,
    ): Long {
        val values = ContentValues().apply {
            put(CalendarContract.Events.CALENDAR_ID, calendarId)
            put(CalendarContract.Events.TITLE, title)
            put(CalendarContract.Events.DTSTART, startMillis)
            put(CalendarContract.Events.DTEND, endMillis)
            put(CalendarContract.Events.EVENT_TIMEZONE, timeZone)
            put(CalendarContract.Events.ALL_DAY, if (allDay) 1 else 0)
        }
        val inserted = contentResolver.insert(CalendarContract.Events.CONTENT_URI, values)
            ?: error("Calendar Provider did not create a synthetic event")
        return inserted.lastPathSegment?.toLongOrNull()
            ?: error("Calendar Provider returned an invalid synthetic event ID")
    }

    private fun cleanupFixture() {
        val calendarId = preferences.getLong(KEY_CALENDAR_ID, NO_ID)
        if (calendarId == NO_ID) {
            status.text = "No tracked synthetic fixture remains."
            return
        }
        try {
            val deleted = removeTrackedFixture()
            status.text = if (!deleted) {
                "The tracked calendar no longer matches this synthetic fixture. No provider records were changed."
            } else {
                "Removed only the tracked $CALENDAR_DISPLAY_NAME fixture and its fabricated events, if present."
            }
        } catch (_: SecurityException) {
            status.text = "Calendar permission is required to clean the tracked fixture."
        } catch (error: Exception) {
            status.text = "Synthetic fixture cleanup failed (${error.javaClass.simpleName})."
        }
    }

    private fun removeTrackedFixture(): Boolean {
        val calendarId = preferences.getLong(KEY_CALENDAR_ID, NO_ID)
        if (calendarId == NO_ID) return true
        val calendarSelection = "${CalendarContract.Calendars._ID} = ? AND ${CalendarContract.Calendars.ACCOUNT_NAME} = ? AND ${CalendarContract.Calendars.ACCOUNT_TYPE} = ? AND ${CalendarContract.Calendars.NAME} = ? AND ${CalendarContract.Calendars.CALENDAR_DISPLAY_NAME} = ?"
        val cursor = contentResolver.query(
            CalendarContract.Calendars.CONTENT_URI,
            arrayOf(CalendarContract.Calendars._ID),
            calendarSelection,
            arrayOf(calendarId.toString(), ACCOUNT_NAME, CalendarContract.ACCOUNT_TYPE_LOCAL, CALENDAR_NAME, CALENDAR_DISPLAY_NAME),
            null,
        ) ?: return false
        val calendarExists = cursor.use { it.moveToFirst() }
        if (!calendarExists) {
            preferences.edit().clear().apply()
            return true
        }

        deleteTrackedEvent(preferences.getLong(KEY_TIMED_EVENT_ID, NO_ID), calendarId, TIMED_EVENT_TITLE)
        deleteTrackedEvent(preferences.getLong(KEY_ALL_DAY_EVENT_ID, NO_ID), calendarId, ALL_DAY_EVENT_TITLE)
        val calendarSelectionByIdentity = "${CalendarContract.Calendars._ID} = ? AND ${CalendarContract.Calendars.ACCOUNT_NAME} = ? AND ${CalendarContract.Calendars.ACCOUNT_TYPE} = ? AND ${CalendarContract.Calendars.NAME} = ? AND ${CalendarContract.Calendars.CALENDAR_DISPLAY_NAME} = ?"
        val deleted = contentResolver.delete(
            syncAdapterUri(CalendarContract.Calendars.CONTENT_URI),
            calendarSelectionByIdentity,
            arrayOf(calendarId.toString(), ACCOUNT_NAME, CalendarContract.ACCOUNT_TYPE_LOCAL, CALENDAR_NAME, CALENDAR_DISPLAY_NAME),
        )
        if (deleted > 0) {
            preferences.edit().clear().apply()
            return true
        }
        return false
    }

    private fun deleteTrackedEvent(eventId: Long, calendarId: Long, title: String) {
        if (eventId == NO_ID) return
        val selection = "${CalendarContract.Events._ID} = ? AND ${CalendarContract.Events.CALENDAR_ID} = ? AND ${CalendarContract.Events.TITLE} = ?"
        contentResolver.delete(
            CalendarContract.Events.CONTENT_URI,
            selection,
            arrayOf(eventId.toString(), calendarId.toString(), title),
        )
    }

    private fun syncAdapterUri(uri: android.net.Uri) = uri.buildUpon()
        .appendQueryParameter(CalendarContract.CALLER_IS_SYNCADAPTER, "true")
        .appendQueryParameter(CalendarContract.Calendars.ACCOUNT_NAME, ACCOUNT_NAME)
        .appendQueryParameter(CalendarContract.Calendars.ACCOUNT_TYPE, CalendarContract.ACCOUNT_TYPE_LOCAL)
        .build()

    private fun showStoredState() {
        status.text = if (preferences.getLong(KEY_CALENDAR_ID, NO_ID) == NO_ID) {
            "No synthetic provider records are tracked."
        } else {
            "A synthetic provider fixture is tracked. Tap Clean only after Together verification."
        }
    }

    private fun dateText(calendar: Calendar): String = String.format(
        Locale.ROOT,
        "%04d-%02d-%02d",
        calendar.get(Calendar.YEAR),
        calendar.get(Calendar.MONTH) + 1,
        calendar.get(Calendar.DAY_OF_MONTH),
    )

    companion object {
        private const val PERMISSION_REQUEST = 41
        private const val ACCOUNT_NAME = "together-synthetic-calendar"
        private const val CALENDAR_NAME = "together_synthetic_acceptance"
        private const val CALENDAR_DISPLAY_NAME = "Together Synthetic Calendar"
        private const val TIMED_EVENT_TITLE = "Together synthetic timed event"
        private const val ALL_DAY_EVENT_TITLE = "Together synthetic all-day event"
        private const val KEY_CALENDAR_ID = "calendar_id"
        private const val KEY_TIMED_EVENT_ID = "timed_event_id"
        private const val KEY_ALL_DAY_EVENT_ID = "all_day_event_id"
        private const val NO_ID = -1L
    }
}
