package ir.falino.app.data.repository

import android.content.Context
import org.json.JSONObject

data class TarotCard(
    val id:Int,
    val name:String,
    val meaning:String,
    val love:String,
    val work:String,
    val reflection:String
)

fun loadTarotCards(context:Context):List<TarotCard> = runCatching {
    val root=JSONObject(context.assets.open("tarot_cards.json").bufferedReader().use { it.readText() })
    val array=root.getJSONArray("cards")
    (0 until array.length()).map { index ->
        val item=array.getJSONObject(index)
        TarotCard(
            id=item.getInt("id"),
            name=item.getString("name"),
            meaning=item.getString("meaning"),
            love=item.getString("love"),
            work=item.getString("work"),
            reflection=item.getString("reflection")
        )
    }
}.getOrDefault(emptyList())
