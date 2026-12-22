package dev.together.together.notifications

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class LocalReminderTimeResolverTest {
    @Test
    fun `normal wall time resolves from its IANA zone`() {
        assertEquals(
            1_798_007_400_000L, // 2026-12-23 06:30 UTC
            LocalReminderTimeResolver.resolve(2026, 12, 23, 10, 0, "Asia/Tehran"),
        )
    }

    @Test
    fun `gap resolves to first valid instant after the gap`() {
        assertEquals(
            1_772_953_200_000L, // 2026-03-08 07:00 UTC = 03:00 EDT
            LocalReminderTimeResolver.resolve(2026, 3, 8, 2, 30, "America/New_York"),
        )
    }

    @Test
    fun `overlap selects earlier instant`() {
        assertEquals(
            1_793_511_000_000L, // 2026-11-01 05:30 UTC = first 01:30 EDT
            LocalReminderTimeResolver.resolve(2026, 11, 1, 1, 30, "America/New_York"),
        )
    }

    @Test
    fun `invalid local date or zone is rejected`() {
        assertNull(LocalReminderTimeResolver.resolve(2026, 2, 30, 9, 0, "UTC"))
        assertNull(LocalReminderTimeResolver.resolve(2026, 12, 23, 9, 0, "Not/AZone"))
    }
}
