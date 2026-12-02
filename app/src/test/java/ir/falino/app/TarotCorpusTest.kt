package ir.falino.app

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.File

class TarotCorpusTest {
    @Test
    fun offlineTarotCorpusContainsAll78DistinctAndDetailedCards() {
        val candidates = listOf(
            File("src/main/assets/tarot_cards.json"),
            File("app/src/main/assets/tarot_cards.json")
        )
        val file = candidates.firstOrNull { it.isFile }
        assertTrue("Tarot corpus asset must exist", file != null)

        val content = file!!.readText(Charsets.UTF_8)
        val ids = Regex("\\\"id\\\"\\s*:\\s*(\\d+)")
            .findAll(content).map { it.groupValues[1] }.toList()
        val names = Regex("\\\"name\\\"\\s*:\\s*\\\"((?:\\\\.|[^\\\"\\\\])*)\\\"")
            .findAll(content).map { it.groupValues[1] }.toList()
        val fields = listOf("meaning", "love", "work", "reflection")

        assertEquals("The complete tarot deck must contain 78 cards", 78, ids.size)
        assertEquals("Every tarot card id must be unique", 78, ids.toSet().size)
        assertEquals("Every tarot card name must be unique", 78, names.toSet().size)

        fields.forEach { field ->
            val values = Regex("\\\"$field\\\"\\s*:\\s*\\\"((?:\\\\.|[^\\\"\\\\])*)\\\"")
                .findAll(content).map { it.groupValues[1] }.toList()
            assertEquals("Every card must have a $field interpretation", 78, values.size)
            assertTrue("Every $field interpretation must be substantial", values.all { it.length >= 35 })
        }
    }
}
