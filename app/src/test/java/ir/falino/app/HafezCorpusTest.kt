package ir.falino.app

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.File

class HafezCorpusTest {
    @Test
    fun offlineCorpusHasUniqueCompletePoemsAndAttribution() {
        val candidates = listOf(
            File("src/main/assets/hafez_ghazals.json"),
            File("app/src/main/assets/hafez_ghazals.json")
        )
        val file = candidates.firstOrNull { it.isFile }
        assertTrue("Hafez corpus asset must exist", file != null)

        val content = file!!.readText(Charsets.UTF_8)
        assertTrue("Corpus must credit Ganjoor", content.contains("ganjoor.net"))

        val ids = Regex("\\\"id\\\"\\s*:\\s*(\\d+)").findAll(content)
            .map { it.groupValues[1] }
            .toList()
        val texts = Regex("\\\"text\\\"\\s*:\\s*\\\"((?:\\\\.|[^\\\"\\\\])*)\\\"")
            .findAll(content)
            .map { it.groupValues[1] }
            .toList()

        assertTrue("At least 50 Hafez ghazals should be bundled", ids.size >= 100)
        assertEquals("Every poem id must be unique", ids.size, ids.toSet().size)
        assertEquals("Every poem must include one text field", ids.size, texts.size)
        assertTrue("Every poem should contain substantial verse text", texts.all { it.length > 100 })
    }
}
