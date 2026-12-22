package dev.together.together.notifications

import java.util.Calendar
import java.util.GregorianCalendar
import java.util.TimeZone

/** Resolves canonical local date/time using Together's approved DST policy. */
internal object LocalReminderTimeResolver {
    fun resolve(
        year: Int,
        month: Int,
        day: Int,
        hour: Int,
        minute: Int,
        zoneId: String,
    ): Long? {
        if (!isValidDateTime(year, month, day, hour, minute) || !isValidZone(zoneId)) {
            return null
        }
        val zone = TimeZone.getTimeZone(zoneId)
        val wallTime = GregorianCalendar(TimeZone.getTimeZone("UTC")).apply {
            isLenient = false
            clear()
            set(year, month - 1, day, hour, minute, 0)
            set(Calendar.MILLISECOND, 0)
        }.timeInMillis

        val offsets = mutableSetOf<Int>()
        val scanStart = wallTime - OFFSET_SCAN_RADIUS_MILLIS
        val scanEnd = wallTime + OFFSET_SCAN_RADIUS_MILLIS
        var sample = scanStart
        while (sample <= scanEnd) {
            offsets.add(zone.getOffset(sample))
            sample += OFFSET_SAMPLE_MILLIS
        }
        val exact = offsets.map { offset -> wallTime - offset }
            .filter { instant -> hasLocalFields(instant, zone, year, month, day, hour, minute) }
            .minOrNull()
        if (exact != null) return exact // Earlier instant wins an overlap.

        // A nonexistent local minute falls forward to the first valid wall
        // time after the gap, per the approved scheduling decision.
        var bestLocalTime: Long? = null
        var bestInstant: Long? = null
        var instant = wallTime - GAP_SCAN_RADIUS_MILLIS
        val scanLimit = wallTime + GAP_SCAN_RADIUS_MILLIS
        while (instant <= scanLimit) {
            val localTime = localWallMillis(instant, zone)
            if (localTime >= wallTime && (bestLocalTime == null || localTime < bestLocalTime)) {
                bestLocalTime = localTime
                bestInstant = instant
            }
            instant += MINUTE_MILLIS
        }
        return bestInstant
    }

    private fun hasLocalFields(
        instant: Long,
        zone: TimeZone,
        year: Int,
        month: Int,
        day: Int,
        hour: Int,
        minute: Int,
    ): Boolean {
        val calendar = GregorianCalendar(zone).apply { timeInMillis = instant }
        return calendar.get(Calendar.YEAR) == year &&
            calendar.get(Calendar.MONTH) + 1 == month &&
            calendar.get(Calendar.DAY_OF_MONTH) == day &&
            calendar.get(Calendar.HOUR_OF_DAY) == hour &&
            calendar.get(Calendar.MINUTE) == minute
    }

    private fun localWallMillis(instant: Long, zone: TimeZone): Long {
        val local = GregorianCalendar(zone).apply { timeInMillis = instant }
        return GregorianCalendar(TimeZone.getTimeZone("UTC")).apply {
            clear()
            set(
                local.get(Calendar.YEAR),
                local.get(Calendar.MONTH),
                local.get(Calendar.DAY_OF_MONTH),
                local.get(Calendar.HOUR_OF_DAY),
                local.get(Calendar.MINUTE),
                0,
            )
            set(Calendar.MILLISECOND, 0)
        }.timeInMillis
    }

    private fun isValidZone(value: String): Boolean =
        value == "UTC" || value == "GMT" || TimeZone.getAvailableIDs().contains(value)

    private fun isValidDateTime(
        year: Int,
        month: Int,
        day: Int,
        hour: Int,
        minute: Int,
    ): Boolean {
        if (year !in 1970..9999 || month !in 1..12 || hour !in 0..23 || minute !in 0..59) {
            return false
        }
        val daysInMonth = GregorianCalendar(year, month - 1, 1)
            .getActualMaximum(Calendar.DAY_OF_MONTH)
        return day in 1..daysInMonth
    }

    private const val MINUTE_MILLIS = 60_000L
    private const val OFFSET_SAMPLE_MILLIS = 6 * 60 * 60 * 1000L
    private const val OFFSET_SCAN_RADIUS_MILLIS = 48 * 60 * 60 * 1000L
    private const val GAP_SCAN_RADIUS_MILLIS = 18 * 60 * 60 * 1000L
}
