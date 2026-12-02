package ir.falino.app

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import java.time.LocalDate

class AstronomyEngineTest {
    @Test
    fun calculatesTenFinitePlanetaryPositions() {
        val positions = calculatePlanetPositions(
            LocalDate.of(1990, 5, 20),
            14,
            30,
            "Asia/Tehran"
        )

        assertEquals(10, positions.size)
        assertTrue(positions.all { it.longitude.isFinite() && it.longitude >= 0.0 && it.longitude < 360.0 })
        assertTrue(positions.all { it.degreeInSign.isFinite() && it.degreeInSign >= 0.0 && it.degreeInSign < 30.0 })
    }

    @Test
    fun birthTimezoneChangesApparentPlanetPositions() {
        val date = LocalDate.of(2000, 1, 1)
        val utc = calculatePlanetPositions(date, 12, 0, "UTC")
        val tehran = calculatePlanetPositions(date, 12, 0, "Asia/Tehran")

        assertNotEquals(utc.first().longitude, tehran.first().longitude, 0.1)
    }

    @Test
    fun lunarAgeStaysWithinOneSynodicMonth() {
        val age = moonAge(LocalDate.of(2026, 12, 2))
        assertTrue(age >= 0.0)
        assertTrue(age < 29.5306)
    }
}
