package ir.falino.app

import android.os.Bundle
import android.app.DatePickerDialog
import android.content.res.Configuration
import android.view.ContextThemeWrapper
import android.icu.util.Calendar as IcuCalendar
import android.icu.util.TimeZone as IcuTimeZone
import android.icu.util.ULocale
import android.content.Context
import androidx.activity.ComponentActivity
import androidx.activity.enableEdgeToEdge
import androidx.activity.compose.setContent
import androidx.activity.compose.BackHandler
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import java.time.LocalDate
import java.time.LocalDateTime
import java.time.ZoneId
import java.time.ZoneOffset
import java.util.Locale
import java.time.format.DateTimeFormatter
import io.github.cosinekitty.astronomy.*

private val Gold = Color(0xFF91631F)
private val Night = Color(0xFFF5F0E6)
private val Panel = Color(0xFFFFFFFF)
private val Ink = Color(0xFF302B3D)
private val Muted = Color(0xFF6D6675)

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent { FalgoshaTheme { FalgoshaApp() } }
    }
}

@Composable private fun FalgoshaTheme(content: @Composable () -> Unit) {
    MaterialTheme(colorScheme = lightColorScheme(primary=Gold,secondary=Color(0xFF8C72D8),background=Night,surface=Panel,onBackground=Ink,onSurface=Ink),content=content)
}

internal data class Zodiac(val name:String,val symbol:String,val element:String,val traits:String)
private val zodiac=listOf(
    Zodiac("حمل","♈","آتش","پرانرژی، پیش‌قدم و شجاع"), Zodiac("ثور","♉","خاک","صبور، وفادار و واقع‌گرا"),
    Zodiac("جوزا","♊","هوا","کنجکاو، اجتماعی و خوش‌فکر"), Zodiac("سرطان","♋","آب","احساسی، حمایتگر و خانواده‌دوست"),
    Zodiac("اسد","♌","آتش","خلاق، گرم و بااعتمادبه‌نفس"), Zodiac("سنبله","♍","خاک","دقیق، تحلیل‌گر و منظم"),
    Zodiac("میزان","♎","هوا","متعادل، دیپلمات و زیبایی‌دوست"), Zodiac("عقرب","♏","آب","عمیق، رازدار و پرتلاش"),
    Zodiac("قوس","♐","آتش","ماجراجو، خوش‌بین و مستقل"), Zodiac("جدی","♑","خاک","هدفمند، واقع‌بین و بلندپرواز"),
    Zodiac("دلو","♒","هوا","نوآور، انسان‌دوست و متفاوت"), Zodiac("حوت","♓","آب","هنرمند، همدل و خیال‌پرداز")
)
private val animals=listOf("موش 🐀","گاو 🐂","ببر 🐅","خرگوش 🐇","اژدها 🐉","مار 🐍","اسب 🐎","بز 🐐","میمون 🐒","خروس 🐓","سگ 🐕","خوک 🐖")
private val persianMonths=listOf("فروردین","اردیبهشت","خرداد","تیر","مرداد","شهریور","مهر","آبان","آذر","دی","بهمن","اسفند")
private fun normalizeDigits(value:String):String = buildString {
    value.forEach { ch ->
        append(when(ch) {
            in '۰'..'۹' -> ('0'.code + (ch.code-'۰'.code)).toChar()
            in '٠'..'٩' -> ('0'.code + (ch.code-'٠'.code)).toChar()
            else -> ch
        })
    }
}
private fun persianCalendar():IcuCalendar =
    IcuCalendar.getInstance(IcuTimeZone.getTimeZone("UTC"),ULocale("fa_IR@calendar=persian"))
private fun toJalali(date:LocalDate):Triple<Int,Int,Int> {
    val calendar=persianCalendar()
    calendar.timeInMillis=date.atStartOfDay(ZoneOffset.UTC).toInstant().toEpochMilli()
    return Triple(calendar.get(IcuCalendar.YEAR),calendar.get(IcuCalendar.MONTH)+1,calendar.get(IcuCalendar.DAY_OF_MONTH))
}
private fun fromJalali(year:Int,month:Int,day:Int):LocalDate {
    require(year in 1..3000 && month in 1..12 && day in 1..31) { "Invalid Jalali date" }
    val calendar=persianCalendar()
    calendar.isLenient=false
    calendar.clear()
    calendar.set(IcuCalendar.YEAR,year)
    calendar.set(IcuCalendar.MONTH,month-1)
    calendar.set(IcuCalendar.DAY_OF_MONTH,day)
    calendar.set(IcuCalendar.HOUR_OF_DAY,12)
    val date=java.time.Instant.ofEpochMilli(calendar.timeInMillis).atZone(ZoneOffset.UTC).toLocalDate()
    require(toJalali(date)==Triple(year,month,day)) { "Invalid Jalali date" }
    return date
}
private fun jalaliText(date:LocalDate):String {
    val (year,month,day)=toJalali(date)
    return "$day ${persianMonths[month-1]} $year"
}
private fun animalFor(date:LocalDate):String {
    val calendar=IcuCalendar.getInstance(ULocale("zh_CN@calendar=chinese"))
    calendar.timeZone=IcuTimeZone.getTimeZone("GMT+08:00")
    calendar.timeInMillis=date.atTime(12,0).atZone(ZoneId.of("Asia/Shanghai")).toInstant().toEpochMilli()
    val cyclicalYear=calendar.get(IcuCalendar.YEAR)
    return animals[Math.floorMod(cyclicalYear-1,12)]
}
private fun signFor(d:LocalDate):Zodiac {
    val m=d.monthValue; val n=d.dayOfMonth
    val i=when {
        (m==3&&n>=21)||(m==4&&n<=19)->0; (m==4&&n>=20)||(m==5&&n<=20)->1
        (m==5&&n>=21)||(m==6&&n<=20)->2; (m==6&&n>=21)||(m==7&&n<=22)->3
        (m==7&&n>=23)||(m==8&&n<=22)->4; (m==8&&n>=23)||(m==9&&n<=22)->5
        (m==9&&n>=23)||(m==10&&n<=22)->6; (m==10&&n>=23)||(m==11&&n<=21)->7
        (m==11&&n>=22)||(m==12&&n<=21)->8; (m==12&&n>=22)||(m==1&&n<=19)->9
        (m==1&&n>=20)||(m==2&&n<=18)->10; else->11
    }; return zodiac[i]
}
private fun astronomyTime(date:LocalDate,hour:Int=12,minute:Int=0,timeZone:String="UTC"):Time {
    val zone=ZoneId.of(timeZone)
    val instant=LocalDateTime.of(date.year,date.monthValue,date.dayOfMonth,hour,minute).atZone(zone).toInstant()
    return Time.fromMillisecondsSince1970(instant.toEpochMilli())
}
internal fun moonAge(date:LocalDate):Double {
    val time=astronomyTime(date)
    val previousNewMoon=searchMoonPhase(0.0,time,-35.0)
    return previousNewMoon?.let { (time.ut-it.ut).coerceIn(0.0,29.530588853) }
        ?: (moonPhase(time)/360.0*29.530588853)
}
private fun moonFor(date:LocalDate):String {
    val phase=moonPhase(astronomyTime(date))
    return when {
        phase<22.5||phase>=337.5->"ماه نو 🌑"
        phase<67.5->"هلال افزاینده 🌒"
        phase<112.5->"تربیع اول 🌓"
        phase<157.5->"کوژ افزاینده 🌔"
        phase<202.5->"ماه کامل 🌕"
        phase<247.5->"کوژ کاهنده 🌖"
        phase<292.5->"تربیع آخر 🌗"
        else->"هلال کاهنده 🌘"
    }
}
internal data class PlanetPosition(val name:String,val sign:Zodiac,val longitude:Double,val degreeInSign:Double)
internal fun calculatePlanetPositions(date:LocalDate,hour:Int,minute:Int,timeZone:String):List<PlanetPosition> {
    require(hour in 0..23 && minute in 0..59)
    val time=astronomyTime(date,hour,minute,timeZone)
    val rotation=rotationEqjEct(time)
    val bodies=listOf(
        Body.Sun to "خورشید",Body.Moon to "ماه",Body.Mercury to "عطارد",
        Body.Venus to "زهره",Body.Mars to "مریخ",Body.Jupiter to "مشتری",
        Body.Saturn to "زحل",Body.Uranus to "اورانوس",Body.Neptune to "نپتون",
        Body.Pluto to "پلوتو"
    )
    return bodies.map { (body,name) ->
        val ecliptic=rotation.rotate(geoVector(body,time,Aberration.Corrected)).toSpherical()
        val longitude=((ecliptic.lon%360.0)+360.0)%360.0
        val index=(longitude/30.0).toInt().coerceIn(0,11)
        PlanetPosition(name,zodiac[index],longitude,longitude-index*30.0)
    }
}
private val messages=listOf("امروز فرصتی برای دیدن یک مسیر تازه داری؛ پیش از تصمیم، جزئیات را بررسی کن.","یک گفت‌وگوی صادقانه می‌تواند سوءتفاهمی قدیمی را کم‌رنگ کند.","به جای عجله، یک قدم کوچک اما پیوسته بردار؛ استمرار امروز ارزشمند است.","در کارهایت انعطاف داشته باش؛ شاید بهترین راه‌حل از جایی غیرمنتظره برسد.","برای خودت زمانی کنار بگذار و انرژی‌ات را متعادل کن.")
private data class Feature(val title:String,val sub:String,val emoji:String)
private val features=listOf(
    Feature("فال روزانه","پیام امروز ستاره‌ها","☀️"),Feature("فال ماهانه","۱۲ ماه شمسی؛ تعبیر جداگانه","🌙"),Feature("فال سالانه","۱۲ حیوان سال چینی","✨"),
    Feature("ماه و تقویم قمری","فاز و روشنایی ماه","🌘"),Feature("حیوان سال","طالع‌بینی دوازده‌گانه","🐉"),Feature("چارت تولد","نقشه نمادین آسمان","🪐"),
    Feature("سازگاری دو نفر","تحلیل نمادین رابطه دو نفر","💞"),Feature("فال تاروت","یک کارت برای تأمل","🃏"),Feature("فال حافظ","غزل، معنی و تعبیر نیت","📜"),
    Feature("فال عشق","نگاهی به رابطه","💗"),Feature("فال شانس","عدد و رنگ نمادین","🍀"),Feature("پروفایل تولد","اطلاعات شخصی تو","👤")
)

private data class HafezPoem(val id:Int,val title:String,val verses:String,val meaning:String,val source:String)
private fun loadHafezPoems(context:Context):List<HafezPoem> = runCatching {
    val json=context.assets.open("hafez_ghazals.json").bufferedReader().use { it.readText() }
    val array=org.json.JSONObject(json).getJSONArray("poems")
    (0 until array.length()).mapNotNull { i ->
        val item=array.getJSONObject(i)
        val verses=item.optString("text").trim()
        if(verses.isBlank()) null else HafezPoem(
            id=item.optInt("id",i), title=item.optString("title","غزل حافظ"),
            verses=verses,
            meaning=item.optString("summary",""),
            source=item.optString("source","https://ganjoor.net")
        )
    }
}.getOrDefault(emptyList())

private data class TarotCard(
    val id:Int,
    val name:String,
    val meaning:String,
    val love:String,
    val work:String,
    val reflection:String
)

private fun loadTarotCards(context:Context):List<TarotCard> = runCatching {
    val root=org.json.JSONObject(context.assets.open("tarot_cards.json").bufferedReader().use { it.readText() })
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

@Composable private fun TarotContent() {
    var spread by remember { mutableIntStateOf(1) }
    var drawn by remember { mutableStateOf<List<TarotCard>>(emptyList()) }
    val context=LocalContext.current
    val cards=remember { loadTarotCards(context) }
    val positions=if(spread==1) listOf("پیام اکنون") else listOf("ریشه و گذشته","وضعیت اکنون","مسیر پیش رو")
    Column(verticalArrangement=Arrangement.spacedBy(12.dp)) {
        Card(
            colors=CardDefaults.cardColors(containerColor=Color(0xFFF0E8F0)),
            shape=RoundedCornerShape(24.dp)
        ) {
            Column(
                Modifier.fillMaxWidth().padding(18.dp),
                verticalArrangement=Arrangement.spacedBy(10.dp)
            ) {
                Text("فال تاروت",color=Color(0xFF765486),fontSize=21.sp,fontWeight=FontWeight.Bold)
                Text(
                    "نیتت را در ذهن نگه دار و نوع چیدمان را انتخاب کن. هر کارت، تعبیر جداگانه‌ای برای رابطه، کار و شناخت خودت دارد.",
                    color=Ink,lineHeight=23.sp,fontSize=13.sp
                )
                Row(horizontalArrangement=Arrangement.spacedBy(8.dp)) {
                    FilterChip(
                        selected=spread==1,
                        onClick={spread=1;drawn=emptyList()},
                        label={Text("تک‌کارت")}
                    )
                    FilterChip(
                        selected=spread==3,
                        onClick={spread=3;drawn=emptyList()},
                        label={Text("سه‌کارتی")}
                    )
                }
                Button(
                    onClick={drawn=cards.shuffled().take(spread)},
                    enabled=cards.size==78,
                    modifier=Modifier.fillMaxWidth(),
                    colors=ButtonDefaults.buttonColors(containerColor=Color(0xFF765486))
                ) {
                    Text(if(spread==1) "کارت من را انتخاب کن" else "نمایش چیدمان سه‌کارتی")
                }
                if(cards.size!=78) {
                    Text("بارگذاری کارت‌ها کامل نشد. لطفاً برنامه را دوباره باز کن.",color=Color(0xFFB3261E),fontSize=12.sp)
                } else {
                    Text("مجموعه کامل ۷۸ کارت آماده است.",color=Muted,fontSize=10.sp)
                }
            }
        }
        drawn.forEachIndexed { index,card ->
            Card(
                colors=CardDefaults.cardColors(containerColor=Panel),
                shape=RoundedCornerShape(22.dp),
                elevation=CardDefaults.cardElevation(defaultElevation=2.dp)
            ) {
                Column(
                    Modifier.fillMaxWidth().padding(17.dp),
                    verticalArrangement=Arrangement.spacedBy(10.dp)
                ) {
                    Text(positions.getOrElse(index){"کارت ${index+1}"},color=Gold,fontWeight=FontWeight.Bold,fontSize=12.sp)
                    Text(card.name,fontSize=19.sp,fontWeight=FontWeight.Bold,color=Ink)
                    Text(card.meaning,color=Ink,fontSize=14.sp,lineHeight=25.sp)
                    Divider(color=Color(0xFFEDE6EE))
                    Text("عشق و روابط",color=Color(0xFF765486),fontWeight=FontWeight.Bold,fontSize=13.sp)
                    Text(card.love,color=Ink,fontSize=13.sp,lineHeight=23.sp)
                    Text("کار و مسیر مالی",color=Color(0xFF765486),fontWeight=FontWeight.Bold,fontSize=13.sp)
                    Text(card.work,color=Ink,fontSize=13.sp,lineHeight=23.sp)
                    Card(colors=CardDefaults.cardColors(containerColor=Color(0xFFF7F2E9)),shape=RoundedCornerShape(14.dp)) {
                        Column(Modifier.fillMaxWidth().padding(12.dp),verticalArrangement=Arrangement.spacedBy(5.dp)) {
                            Text("پرسشی برای تأمل",color=Gold,fontWeight=FontWeight.Bold,fontSize=12.sp)
                            Text(card.reflection,color=Ink,fontSize=13.sp,lineHeight=22.sp)
                        }
                    }
                }
            }
        }
        if(drawn.size==3) {
            Card(colors=CardDefaults.cardColors(containerColor=Color(0xFFF0E8F0)),shape=RoundedCornerShape(18.dp)) {
                Column(Modifier.fillMaxWidth().padding(15.dp),verticalArrangement=Arrangement.spacedBy(6.dp)) {
                    Text("جمع‌بندی چیدمان",color=Color(0xFF765486),fontWeight=FontWeight.Bold)
                    val past=drawn[0]
                    val present=drawn[1]
                    val future=drawn[2]
                    Text(
                        "ریشه موضوع با «${past.name}» و پیام آن یعنی ${past.meaning} به تصویر کشیده می‌شود. در زمان حال، «${present.name}» توجهت را به این نکته جلب می‌کند: ${present.meaning} مسیر پیش رو با «${future.name}» به این پیشنهاد می‌رسد: ${future.meaning} این سه پیام را کنار هم بگذار و ببین کدام اقدام کوچک، آگاهانه و در اختیار توست.",
                        color=Ink,fontSize=13.sp,lineHeight=23.sp
                    )
                }
            }
        }
        if(drawn.isNotEmpty()) {
            OutlinedButton(onClick={drawn=emptyList()},modifier=Modifier.fillMaxWidth()) {
                Text("گرفتن فال تازه",color=Color(0xFF765486))
            }
        }
        Text(
            "تاروت ابزار پیش‌بینی علمی نیست؛ این برداشت‌ها برای سرگرمی و خوداندیشی‌اند و جایگزین تصمیم‌گیری آگاهانه نمی‌شوند.",
            color=Muted,fontSize=11.sp,lineHeight=18.sp
        )
    }
}

@Composable private fun FalgoshaApp() {
    var page by remember { mutableStateOf("خانه") }
    var selected by remember { mutableStateOf<String?>(null) }
    val context = LocalContext.current
    val prefs = remember { context.getSharedPreferences("falino_profile", Context.MODE_PRIVATE) }
    var showFirstRun by remember { mutableStateOf(!prefs.getBoolean("profile_complete",false)) }
    var firstRunBirth by remember { mutableStateOf(LocalDate.of(2000,1,1)) }
    var firstRunHour by remember { mutableStateOf("12") }
    var firstRunMinute by remember { mutableStateOf("0") }
    var firstRunCity by remember { mutableStateOf("") }
    BackHandler(enabled=selected!=null || page!="خانه") {
        if(selected!=null) selected=null else page="خانه"
    }
    var birth by remember { mutableStateOf(runCatching { LocalDate.of(prefs.getInt("year",2000),prefs.getInt("month",1),prefs.getInt("day",1)) }.getOrDefault(LocalDate.of(2000,1,1))) }
    var birthHour by remember { mutableStateOf(prefs.getInt("hour",12).toString()) }
    var birthMinute by remember { mutableStateOf(prefs.getInt("minute",0).toString()) }
    var birthCity by remember { mutableStateOf(prefs.getString("city","") ?: "") }
    var birthTimeZone by remember { mutableStateOf(prefs.getString("timezone","Asia/Tehran") ?: "Asia/Tehran") }
    val sign=remember(birth,birthHour,birthMinute,birthTimeZone) {
        runCatching {
            calculatePlanetPositions(birth,birthHour.toIntOrNull()?.coerceIn(0,23)?:12,birthMinute.toIntOrNull()?.coerceIn(0,59)?:0,birthTimeZone).first().sign
        }.getOrDefault(signFor(birth))
    }
    val today=LocalDate.now()
    Column(Modifier.fillMaxSize().background(Brush.verticalGradient(listOf(Color(0xFFF7F2E9),Night,Color(0xFFEDE5D8)))).windowInsetsPadding(WindowInsets.safeDrawing)) {
        Row(Modifier.fillMaxWidth().padding(20.dp),verticalAlignment=Alignment.CenterVertically) {
            Column(Modifier.weight(1f)){Text("فال‌گشا",color=Gold,fontSize=28.sp,fontWeight=FontWeight.Bold);Text("جهانی از نشانه‌ها، برای شناخت بهتر خودت",color=Color(0xFF6D6675),fontSize=11.sp)}
            Text("✦",color=Gold,fontSize=32.sp)
        }
        Box(Modifier.weight(1f).fillMaxWidth()) {
            if(selected!=null) Detail(selected!!,sign,birth,today,birthHour,birthMinute,birthCity,birthTimeZone){selected=null}
            else when(page) {"خانه"->Home(sign,birth,today){selected=it};"کشف فال‌ها"->Explore{selected=it};else->Profile(birth,birthHour,birthMinute,birthCity,birthTimeZone,sign) { date,hour,minute,city,timeZone ->
                birth=date; birthHour=hour.toString(); birthMinute=minute.toString(); birthCity=city; birthTimeZone=timeZone
                prefs.edit().putInt("year",date.year).putInt("month",date.monthValue).putInt("day",date.dayOfMonth)
                    .putInt("hour",hour).putInt("minute",minute).putString("city",city).putString("timezone",timeZone).putBoolean("profile_complete",true).apply()
            }}
        }
        if(selected==null) NavigationBar(containerColor=Color(0xFFFFFFFF),contentColor=Gold,windowInsets=WindowInsets(0,0,0,0)) {
            listOf("خانه","کشف فال‌ها","پروفایل").forEach { label ->
                NavigationBarItem(selected=page==label,onClick={page=label},icon={Text(if(label=="خانه")"⌂" else if(label=="کشف فال‌ها")"✧" else "◉")},label={Text(label)})
            }
        }
        if(showFirstRun) {
            AlertDialog(
                onDismissRequest={},
                title={Text("به فال‌گشا خوش آمدی ✨",color=Gold)},
                text={
                    Column(verticalArrangement=Arrangement.spacedBy(9.dp)) {
                        Text("برای نمایش فال‌های مرتبط با تولدت، تاریخ تولدت را ثبت کن. این اطلاعات فقط روی همین دستگاه ذخیره می‌شود.",color=Ink,lineHeight=22.sp)
                        JalaliDateSelector("تاریخ تولد شمسی",firstRunBirth){firstRunBirth=it}
                        OutlinedTextField(value=firstRunHour,onValueChange={firstRunHour=normalizeDigits(it).filter(Char::isDigit).take(2)},label={Text("ساعت تولد (اختیاری)")},singleLine=true)
                        OutlinedTextField(value=firstRunMinute,onValueChange={firstRunMinute=normalizeDigits(it).filter(Char::isDigit).take(2)},label={Text("دقیقه (اختیاری)")},singleLine=true)
                        OutlinedTextField(value=firstRunCity,onValueChange={firstRunCity=it},label={Text("شهر محل تولد (اختیاری)")},singleLine=true)
                    }
                },
                confirmButton={
                    TextButton(onClick={
                        val h=firstRunHour.toIntOrNull() ?: 12
                        val m=firstRunMinute.toIntOrNull() ?: 0
                        if(h in 0..23 && m in 0..59) {
                            birth=firstRunBirth;birthHour=h.toString();birthMinute=m.toString();birthCity=firstRunCity.trim()
                            prefs.edit().putInt("year",birth.year).putInt("month",birth.monthValue).putInt("day",birth.dayOfMonth)
                                .putInt("hour",h).putInt("minute",m).putString("city",birthCity)
                                .putString("timezone",birthTimeZone).putBoolean("profile_complete",true).apply()
                            showFirstRun=false
                        }
                    }) { Text("ثبت و شروع") }
                }
            )
        }
    }
}
@Composable private fun Home(sign:Zodiac,birth:LocalDate,today:LocalDate,open:(String)->Unit) {
    val dailyMessage=messages[Math.floorMod(today.toEpochDay().toInt()+zodiac.indexOf(sign)*13,messages.size)]
    Column(
        Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal=18.dp, vertical=8.dp),
        verticalArrangement=Arrangement.spacedBy(18.dp)
    ) {
        Card(
            modifier=Modifier.fillMaxWidth(),
            shape=RoundedCornerShape(28.dp),
            colors=CardDefaults.cardColors(containerColor=Color.Transparent),
            elevation=CardDefaults.cardElevation(defaultElevation=3.dp)
        ) {
            Column(
                Modifier.background(Brush.linearGradient(listOf(Color(0xFF3B2C49),Color(0xFF70546F),Color(0xFF8A6B72))))
                    .fillMaxWidth().padding(21.dp),
                verticalArrangement=Arrangement.spacedBy(12.dp)
            ) {
                Row(verticalAlignment=Alignment.CenterVertically) {
                    Text("✦  پیام امروز تو",color=Color(0xFFE8CB91),fontSize=13.sp,fontWeight=FontWeight.SemiBold)
                    Spacer(Modifier.weight(1f))
                    Text("ویژه‌ی تو",color=Color(0xFFF4E9D8),fontSize=11.sp)
                }
                Text(dailyMessage,color=Color(0xFFFFFBF4),fontSize=17.sp,lineHeight=29.sp,fontWeight=FontWeight.Medium)
                Row(verticalAlignment=Alignment.CenterVertically) {
                    Text(sign.symbol+"  "+sign.name+"  ·  "+animalFor(birth),color=Color(0xFFE9DCCB),fontSize=11.sp)
                    Spacer(Modifier.weight(1f))
                    TextButton(onClick={open("فال روزانه")}) {
                        Text("ادامه‌ی فال  ›",color=Color(0xFFF0D49D),fontWeight=FontWeight.Bold)
                    }
                }
            }
        }

        Row(horizontalArrangement=Arrangement.spacedBy(10.dp)) {
            Tile("امشب به آسمان نگاه کن",moonFor(today),Modifier.weight(1f),"☾"){open("ماه و تقویم قمری")}
            Tile("نشان تولدت",sign.name+" · "+sign.element,Modifier.weight(1f),sign.symbol){open("چارت تولد")}
        }

        Column(verticalArrangement=Arrangement.spacedBy(10.dp)) {
            Row(verticalAlignment=Alignment.CenterVertically) {
                Column(Modifier.weight(1f)) {
                    Text("از کجا شروع کنیم؟",fontSize=18.sp,fontWeight=FontWeight.Bold,color=Ink)
                    Text("سه تجربه‌ی محبوب فال‌گشا",fontSize=11.sp,color=Muted)
                }
                Text("منتخب",color=Gold,fontSize=11.sp,fontWeight=FontWeight.Bold)
            }
            Row(horizontalArrangement=Arrangement.spacedBy(10.dp)) {
                FeatureTile(Feature("فال حافظ","غزل، معنا و تعبیر نیت","📜"),Modifier.weight(1f)){open("فال حافظ")}
                FeatureTile(Feature("فال تاروت","۷۸ کارت و چیدمان نمادین","🃏"),Modifier.weight(1f)){open("فال تاروت")}
            }
            Row(horizontalArrangement=Arrangement.spacedBy(10.dp)) {
                FeatureTile(Feature("فال عشق","نگاهی تازه به رابطه","♡"),Modifier.weight(1f)){open("فال عشق")}
                FeatureTile(Feature("فال روزانه","پیام و پیشنهاد امروز","✧"),Modifier.weight(1f)){open("فال روزانه")}
            }
        }

        Column(verticalArrangement=Arrangement.spacedBy(10.dp)) {
            Text("جهان فال‌گشا",fontSize=18.sp,fontWeight=FontWeight.Bold,color=Ink)
            Text("هر بار می‌توانی از زاویه‌ای تازه به خودت نگاه کنی.",fontSize=11.sp,color=Muted)
            features.filterNot { it.title in listOf("فال حافظ","فال تاروت","فال عشق","فال روزانه") || it.title=="پروفایل تولد" }
                .chunked(2).forEach { row ->
                    Row(horizontalArrangement=Arrangement.spacedBy(10.dp)) {
                        row.forEach { feature -> FeatureTile(feature,Modifier.weight(1f)){open(feature.title)} }
                        if(row.size==1) Spacer(Modifier.weight(1f))
                    }
                }
        }

        Card(
            colors=CardDefaults.cardColors(containerColor=Color(0xFFF0E8F0)),
            shape=RoundedCornerShape(22.dp)
        ) {
            Row(Modifier.fillMaxWidth().clickable{open("پروفایل تولد")}.padding(16.dp),verticalAlignment=Alignment.CenterVertically) {
                Text("✧",fontSize=27.sp,color=Color(0xFF80638B))
                Spacer(Modifier.width(12.dp))
                Column(Modifier.weight(1f)) {
                    Text("فال‌هایت را شخصی‌تر کن",fontWeight=FontWeight.Bold,color=Ink,fontSize=14.sp)
                    Text("اطلاعات تولدت را کامل کن تا تحلیل‌های دقیق‌تری ببینی.",color=Muted,fontSize=11.sp,lineHeight=18.sp)
                }
                Text("‹",color=Gold,fontSize=24.sp)
            }
        }
        Text("فال‌گشا برای سرگرمی و خوداندیشی است؛ هیچ فالی آینده را با قطعیت پیش‌بینی نمی‌کند.",color=Muted,fontSize=10.sp,lineHeight=17.sp)
        Spacer(Modifier.height(8.dp))
    }
}

@Composable private fun Explore(open:(String)->Unit) {
    LazyColumn(
        Modifier.fillMaxSize().padding(horizontal=18.dp, vertical=10.dp),
        verticalArrangement=Arrangement.spacedBy(10.dp)
    ) {
        item {
            Column(verticalArrangement=Arrangement.spacedBy(4.dp)) {
                Text("کتابخانه‌ی فال‌گشا",fontSize=22.sp,fontWeight=FontWeight.Bold,color=Ink)
                Text("هر کدام را که با حال و نیتت نزدیک‌تر است انتخاب کن.",color=Muted,fontSize=12.sp)
                Spacer(Modifier.height(8.dp))
            }
        }
        items(features.filterNot { it.title=="پروفایل تولد" }) { feature ->
            FeatureTile(feature,Modifier.fillMaxWidth()){open(feature.title)}
        }
        item { Spacer(Modifier.height(12.dp)) }
    }
}

private val timezoneOptions=listOf(
    "Asia/Tehran" to "ایران · تهران",
    "Europe/Berlin" to "آلمان · برلین",
    "Europe/London" to "بریتانیا · لندن",
    "Europe/Paris" to "فرانسه · پاریس",
    "America/New_York" to "آمریکا · نیویورک",
    "America/Los_Angeles" to "آمریکا · لس‌آنجلس",
    "Asia/Dubai" to "امارات · دبی",
    "Asia/Kabul" to "افغانستان · کابل",
    "Asia/Baghdad" to "عراق · بغداد",
    "Asia/Karachi" to "پاکستان · کراچی",
    "Asia/Kolkata" to "هند · کلکته",
    "UTC" to "UTC"
)
@Composable private fun TimezoneSelector(value:String,onChange:(String)->Unit) {
    var expanded by remember { mutableStateOf(false) }
    Column(verticalArrangement=Arrangement.spacedBy(3.dp)) {
        Text("منطقه زمانی محل تولد",color=Color(0xFF6D6675),fontSize=11.sp)
        Box {
            OutlinedButton(onClick={expanded=true},modifier=Modifier.fillMaxWidth()) {
                Text((timezoneOptions.firstOrNull{it.first==value}?.second ?: value)+"  ▾")
            }
            DropdownMenu(expanded=expanded,onDismissRequest={expanded=false}) {
                timezoneOptions.forEach { (id,label) ->
                    DropdownMenuItem(text={Text(label)},onClick={onChange(id);expanded=false})
                }
            }
        }
    }
}


@Composable private fun JalaliDateSelector(label:String,value:LocalDate?,onChange:(LocalDate)->Unit) {
    val initial=toJalali(value ?: LocalDate.of(2000,1,1))
    var open by remember { mutableStateOf(false) }
    var year by remember(value) { mutableIntStateOf(initial.first) }
    var month by remember(value) { mutableIntStateOf(initial.second) }
    var day by remember(value) { mutableIntStateOf(initial.third) }
    var monthMenu by remember { mutableStateOf(false) }
    var yearMenu by remember { mutableStateOf(false) }
    var dayMenu by remember { mutableStateOf(false) }
    val validDays=(1..31).filter { runCatching { fromJalali(year,month,it) }.isSuccess }
    val safeDay=day.coerceIn(1,validDays.lastOrNull() ?: 29)
    Column(verticalArrangement=Arrangement.spacedBy(4.dp)) {
        Text(label,color=Muted,fontSize=12.sp)
        OutlinedButton(onClick={open=true},modifier=Modifier.fillMaxWidth()) {
            Text(value?.let { jalaliText(it) } ?: "انتخاب تاریخ شمسی",color=Ink)
        }
    }
    if(open) {
        AlertDialog(
            onDismissRequest={open=false},
            title={Text("انتخاب تاریخ تولد شمسی",color=Gold)},
            text={
                Column(verticalArrangement=Arrangement.spacedBy(10.dp)) {
                    Box {
                        OutlinedButton(onClick={yearMenu=true},modifier=Modifier.fillMaxWidth()) { Text("سال: $year  ▾") }
                        DropdownMenu(expanded=yearMenu,onDismissRequest={yearMenu=false}) {
                            (1300..toJalali(LocalDate.now()).first).toList().asReversed().forEach { y ->
                                DropdownMenuItem(text={Text(y.toString())},onClick={year=y;day=day.coerceAtMost(29);yearMenu=false})
                            }
                        }
                    }
                    Box {
                        OutlinedButton(onClick={monthMenu=true},modifier=Modifier.fillMaxWidth()) { Text("ماه: ${persianMonths[month-1]}  ▾") }
                        DropdownMenu(expanded=monthMenu,onDismissRequest={monthMenu=false}) {
                            persianMonths.forEachIndexed { index,name ->
                                DropdownMenuItem(text={Text(name)},onClick={month=index+1;day=day.coerceAtMost(29);monthMenu=false})
                            }
                        }
                    }
                    Box {
                        OutlinedButton(onClick={dayMenu=true},modifier=Modifier.fillMaxWidth()) { Text("روز: $safeDay  ▾") }
                        DropdownMenu(expanded=dayMenu,onDismissRequest={dayMenu=false}) {
                            validDays.forEach { d -> DropdownMenuItem(text={Text(d.toString())},onClick={day=d;dayMenu=false}) }
                        }
                    }
                    Text("تاریخ انتخاب‌شده: $safeDay ${persianMonths[month-1]} $year",color=Muted,fontSize=12.sp)
                }
            },
            confirmButton={TextButton(onClick={runCatching { fromJalali(year,month,safeDay) }.onSuccess(onChange);open=false}) { Text("تأیید") }},
            dismissButton={TextButton(onClick={open=false}) { Text("انصراف") }}
        )
    }
}
@Composable private fun Profile(
    date:LocalDate, hour:String, minute:String, city:String, timeZone:String, sign:Zodiac,
    save:(LocalDate,Int,Int,String,String)->Unit
) {
    var selectedBirth by remember(date) { mutableStateOf(date) }
    var hourText by remember(hour) { mutableStateOf(hour) }
    var minuteText by remember(minute) { mutableStateOf(minute) }
    var cityText by remember(city) { mutableStateOf(city) }
    var timeZoneText by remember(timeZone) { mutableStateOf(timeZone) }
    var error by remember { mutableStateOf("") }
    var saved by remember { mutableStateOf(false) }
    Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(18.dp),horizontalAlignment=Alignment.CenterHorizontally) {
        Text("پروفایل تولد",fontSize=22.sp,fontWeight=FontWeight.Bold,color=Gold)
        Text("اطلاعات تولدت را وارد کن تا بخش‌های فال‌گشا شخصی‌سازی شوند.",color=Muted,textAlign=TextAlign.Center)
        Spacer(Modifier.height(18.dp))
        Card(colors=CardDefaults.cardColors(containerColor=Panel),shape=RoundedCornerShape(20.dp)) {
            Column(Modifier.fillMaxWidth().padding(16.dp),verticalArrangement=Arrangement.spacedBy(10.dp)) {
                Text("تاریخ تولد",color=Gold,fontWeight=FontWeight.SemiBold)
                JalaliDateSelector("تاریخ تولد شمسی",selectedBirth) { selectedBirth=it;saved=false }
                Text("ساعت تولد (در صورت اطلاع)",color=Gold,fontWeight=FontWeight.SemiBold)
                Row(horizontalArrangement=Arrangement.spacedBy(8.dp)) {
                    OutlinedTextField(value=hourText,onValueChange={hourText=normalizeDigits(it).filter(Char::isDigit).take(2);saved=false},label={Text("ساعت ۰ تا ۲۳")},modifier=Modifier.weight(1f),singleLine=true)
                    OutlinedTextField(value=minuteText,onValueChange={minuteText=normalizeDigits(it).filter(Char::isDigit).take(2);saved=false},label={Text("دقیقه ۰ تا ۵۹")},modifier=Modifier.weight(1f),singleLine=true)
                }
                OutlinedTextField(value=cityText,onValueChange={cityText=it; saved=false},label={Text("شهر محل تولد")},modifier=Modifier.fillMaxWidth(),singleLine=true)
                TimezoneSelector(timeZoneText){timeZoneText=it;saved=false}
                if(error.isNotBlank()) Text(error,color=Color(0xFFB3261E),fontSize=12.sp)
                if(saved) Text("اطلاعات تولد ذخیره شد ✓",color=Gold,fontSize=13.sp)
                Button(onClick={
                    val parsed=runCatching {
                        val h=hourText.ifBlank { "12" }.toInt()
                        val min=minuteText.ifBlank { "0" }.toInt()
                        require(h in 0..23 && min in 0..59)
                        Triple(selectedBirth,h,min)
                    }
                    if(parsed.isSuccess) {
                        val v=parsed.getOrThrow(); save(v.first,v.second,v.third,cityText.trim(),timeZoneText)
                        error=""; saved=true
                    } else { error="ساعت واردشده معتبر نیست؛ ساعت باید بین ۰۰ تا ۲۳ و دقیقه بین ۰۰ تا ۵۹ باشد." }
                },modifier=Modifier.fillMaxWidth(),colors=ButtonDefaults.buttonColors(containerColor=Color(0xFF7955A6))) { Text("ذخیره اطلاعات تولد") }
            }
        }
        Spacer(Modifier.height(16.dp))
        Card(colors=CardDefaults.cardColors(containerColor=Color(0xFFEDE5D8)),shape=RoundedCornerShape(20.dp)) {
            Column(Modifier.fillMaxWidth().padding(16.dp)) {
                Text("نمای کلی طالع تو",color=Gold,fontWeight=FontWeight.Bold,fontSize=17.sp)
                Spacer(Modifier.height(8.dp))
                Text(sign.symbol+"  نشان خورشیدی: "+sign.name,fontSize=16.sp)
                Text("عنصر: "+sign.element+"  |  ویژگی نمادین: "+sign.traits,color=Color(0xFF5F5868),fontSize=13.sp,lineHeight=22.sp)
                Spacer(Modifier.height(8.dp))
                Text("حیوان سال چینی: "+animalFor(date),color=Gold)
                Text("شهر تولد: "+if(city.isBlank()) "ثبت نشده" else city,color=Muted,fontSize=12.sp)
                Text("منطقه زمانی: "+timeZone,color=Muted,fontSize=12.sp)
            }
        }
        Spacer(Modifier.height(14.dp))
        Text("تاریخ تولد را با تقویم شمسی انتخاب کن. برای محاسبه موقعیت سیارات، منطقه زمانی تولد هم ثبت می‌شود. برای طالع صعودی و خانه‌ها، مختصات دقیق شهر تولد نیز لازم است.",color=Color(0xFF6D6675),fontSize=11.sp,lineHeight=19.sp,textAlign=TextAlign.Center)
        Spacer(Modifier.height(24.dp))
    }
}

@Composable private fun GenderSelector(label:String,value:String,onChange:(String)->Unit) {
    var expanded by remember { mutableStateOf(false) }
    Column(verticalArrangement=Arrangement.spacedBy(3.dp)) {
        Text(label,color=Color(0xFF6D6675),fontSize=11.sp)
        Box {
            OutlinedButton(onClick={expanded=true},modifier=Modifier.fillMaxWidth()) { Text(value+"  ▾") }
            DropdownMenu(expanded=expanded,onDismissRequest={expanded=false}) {
                listOf("زن","مرد","تعیین نشده").forEach { option ->
                    DropdownMenuItem(text={Text(option)},onClick={onChange(option);expanded=false})
                }
            }
        }
    }
}


private data class CompatibilityResult(
    val first:Zodiac,val second:Zodiac,val firstDate:LocalDate,val secondDate:LocalDate,
    val level:String,val note:String
)

@Composable private fun CompatibilityContent(defaultBirth:LocalDate) {
    var relation by remember { mutableStateOf("دوست‌دختر و دوست‌پسر") }
    var relationMenu by remember { mutableStateOf(false) }
    var firstBirth by remember(defaultBirth) { mutableStateOf(defaultBirth) }
    var secondBirth by remember { mutableStateOf<LocalDate?>(null) }
    var firstGender by remember { mutableStateOf("تعیین نشده") }
    var secondGender by remember { mutableStateOf("تعیین نشده") }

    var result by remember { mutableStateOf<CompatibilityResult?>(null) }
    var error by remember { mutableStateOf("") }
    Column(verticalArrangement=Arrangement.spacedBy(12.dp)) {
        Card(colors=CardDefaults.cardColors(containerColor=Color(0xFFEDE5D8)),shape=RoundedCornerShape(18.dp)) {
            Column(Modifier.fillMaxWidth().padding(16.dp),verticalArrangement=Arrangement.spacedBy(8.dp)) {
                Text("نوع رابطه",color=Gold,fontWeight=FontWeight.Bold)
                Box {
                    OutlinedButton(onClick={relationMenu=true},modifier=Modifier.fillMaxWidth()) { Text(relation+"  ▾") }
                    DropdownMenu(expanded=relationMenu,onDismissRequest={relationMenu=false}) {
                        listOf("زن و شوهر","نامزد","دوست‌دختر و دوست‌پسر","دو دوست","آشنایی").forEach { item ->
                            DropdownMenuItem(text={Text(item)},onClick={relation=item;relationMenu=false;result=null})
                        }
                    }
                }
                Text("نفر اول",color=Gold,fontWeight=FontWeight.Bold)
                GenderSelector("جنسیت نفر اول",firstGender){firstGender=it;result=null}
                JalaliDateSelector("تاریخ تولد شمسی نفر اول",firstBirth) { firstBirth=it;result=null }
                TextButton(onClick={firstBirth=defaultBirth;result=null}) { Text("استفاده از تاریخ تولد پروفایل",color=Gold) }
                Divider(color=Color(0xFFD8CCBA))
                Text("نفر دوم",color=Gold,fontWeight=FontWeight.Bold)
                GenderSelector("جنسیت نفر دوم",secondGender){secondGender=it;result=null}
                JalaliDateSelector("تاریخ تولد شمسی نفر دوم",secondBirth) { secondBirth=it;result=null }
                if(error.isNotBlank()) Text(error,color=Color(0xFFB3261E),fontSize=12.sp)
                Button(onClick={
                    val parsed=runCatching {
                        require(secondBirth!=null) { "تاریخ نفر دوم را انتخاب کن" }
                        Pair(firstBirth,secondBirth!!)
                    }
                    if(parsed.isFailure) error="تاریخ شمسی هر دو نفر را انتخاب کن."
                    else {
                        val firstDate=parsed.getOrThrow().first
                        val secondDate=parsed.getOrThrow().second
                        val firstSign=signFor(firstDate)
                        val secondSign=signFor(secondDate)
                        val level=when {
                            firstSign.element==secondSign.element->"هم‌مسیر"
                            (firstSign.element=="آتش"&&secondSign.element=="هوا")||(firstSign.element=="هوا"&&secondSign.element=="آتش")||
                            (firstSign.element=="خاک"&&secondSign.element=="آب")||(firstSign.element=="آب"&&secondSign.element=="خاک")->"مکمل"
                            else->"نیازمند شناخت بیشتر"
                        }
                        val elementNote=when(level) {
                            "هم‌مسیر"->"در طالع‌بینی نمادین، عنصر مشترک می‌تواند به شباهت در شیوه ابراز انرژی اشاره کند؛ تفاوت‌های فردی را هم جدی بگیرید."
                            "مکمل"->"در این الگوی نمادین، تفاوت عنصرها می‌تواند مکمل یکدیگر باشد؛ گفت‌وگو و احترام به نیازهای متفاوت مهم است."
                            else->"عنصرهای متفاوت می‌توانند فرصت یادگیری از یکدیگر باشند؛ درباره انتظارات و مرزها شفاف صحبت کنید."
                        }
                        val relationNote=when(relation) {
                            "زن و شوهر"->"در زندگی مشترک، تقسیم مسئولیت، اعتماد و حل اختلاف اهمیت بیشتری از طالع تولد دارد."
                            "نامزد"->"برای تصمیم مشترک، درباره ارزش‌ها، مسائل مالی، خانواده و سبک زندگی گفت‌وگوی روشن داشته باشید."
                            "دوست‌دختر و دوست‌پسر"->"در رابطه عاطفی، رضایت دوطرفه، صداقت و احترام به مرزهای یکدیگر پایه اصلی رابطه است."
                            "دو دوست"->"در دوستی، اعتماد، همراهی و توانایی پذیرفتن تفاوت‌ها مهم است."
                            else->"برای شناخت بهتر، به رفتار واقعی، ارزش‌ها و شیوه گفت‌وگوی دو نفر توجه کنید."
                        }
                        result=CompatibilityResult(firstSign,secondSign,firstDate,secondDate,level,elementNote+" "+relationNote)
                        error=""
                    }
                },modifier=Modifier.fillMaxWidth(),colors=ButtonDefaults.buttonColors(containerColor=Color(0xFF7955A6))) { Text("مشاهده تحلیل دو نفر") }
            }
        }
        result?.let { r ->
            Card(colors=CardDefaults.cardColors(containerColor=Color(0xFFFFFFFF)),shape=RoundedCornerShape(20.dp)) {
                Column(Modifier.fillMaxWidth().padding(18.dp),horizontalAlignment=Alignment.CenterHorizontally,verticalArrangement=Arrangement.spacedBy(8.dp)) {
                    Text(relation,color=Gold,textAlign=TextAlign.Center)
                    Text(firstGender+" · "+r.first.symbol+" "+r.first.name+" · "+jalaliText(r.firstDate),textAlign=TextAlign.Center)
                    Text(secondGender+" · "+r.second.symbol+" "+r.second.name+" · "+jalaliText(r.secondDate),textAlign=TextAlign.Center)
                    Divider(color=Color(0xFFD8CCBA))
                    Text("هماهنگی نمادین",fontSize=13.sp,color=Muted)
                    Text(r.level,fontSize=27.sp,fontWeight=FontWeight.Bold,color=Gold)
                    Text(r.note,textAlign=TextAlign.Center,lineHeight=24.sp)
                }
            }
        }
        Text("این تحلیل سرگرمی نمادین بر اساس نشان خورشیدی است؛ امتیاز علمی یا پیش‌بینی قطعی رابطه نیست.",color=Color(0xFF6D6675),fontSize=11.sp,lineHeight=19.sp)
    }
}

@Composable private fun BirthChartContent(
    birth:LocalDate,birthHour:String,birthMinute:String,birthCity:String,timeZone:String
) {
    val positions=remember(birth,birthHour,birthMinute,timeZone) {
        runCatching {
            calculatePlanetPositions(
                birth,
                birthHour.toIntOrNull()?.coerceIn(0,23)?:12,
                birthMinute.toIntOrNull()?.coerceIn(0,59)?:0,
                timeZone
            )
        }
    }
    Column(verticalArrangement=Arrangement.spacedBy(10.dp)) {
        Card(colors=CardDefaults.cardColors(containerColor=Color(0xFFEDE5D8)),shape=RoundedCornerShape(20.dp)) {
            Column(Modifier.fillMaxWidth().padding(16.dp),verticalArrangement=Arrangement.spacedBy(6.dp)) {
                Text("نقشه نجومی تولد",color=Gold,fontWeight=FontWeight.Bold,fontSize=20.sp)
                Text("تاریخ: "+jalaliText(birth)+" · ساعت: "+birthHour.padStart(2,'0')+":"+birthMinute.padStart(2,'0'),color=Ink)
                Text("منطقه زمانی: "+timeZone,color=Color(0xFF5F5868),fontSize=12.sp)
                Text("شهر: "+if(birthCity.isBlank()) "ثبت نشده" else birthCity,color=Color(0xFF5F5868),fontSize=12.sp)
            }
        }
        when {
            positions.isFailure -> Text("محاسبه چارت انجام نشد. منطقه زمانی و ساعت تولد را در پروفایل بررسی کن.",color=Color(0xFFB3261E),fontSize=13.sp)
            else -> {
                Text("جایگاه خورشید، ماه و سیارات",color=Gold,fontWeight=FontWeight.Bold,fontSize=16.sp)
                positions.getOrThrow().forEach { p ->
                    Card(colors=CardDefaults.cardColors(containerColor=Color(0xFFFFFFFF)),shape=RoundedCornerShape(14.dp)) {
                        Row(Modifier.fillMaxWidth().padding(horizontal=14.dp,vertical=11.dp),verticalAlignment=Alignment.CenterVertically) {
                            Text(p.name,modifier=Modifier.weight(1f),fontWeight=FontWeight.Medium)
                            Text(p.sign.symbol+" "+p.sign.name,color=Gold,modifier=Modifier.weight(1f),textAlign=TextAlign.Center)
                            Text(String.format(Locale.US,"%.2f°",p.degreeInSign),color=Color(0xFF5F5868),modifier=Modifier.weight(0.7f),textAlign=TextAlign.End)
                        }
                    }
                }
            }
        }
        Text("موقعیت‌ها با Astronomy Engine محاسبه می‌شوند؛ دقت مدل سیارات در حدود یک دقیقه قوسی گزارش شده است. تفسیر طالع‌بینی جنبه نمادین و سرگرمی دارد.",color=Color(0xFF6D6675),fontSize=11.sp,lineHeight=19.sp)
        Text("طالع صعودی و خانه‌های نجومی هنوز نمایش داده نمی‌شوند؛ برای آن‌ها مختصات جغرافیایی دقیق محل تولد لازم است.",color=Color(0xFF6D6675),fontSize=11.sp,lineHeight=19.sp)
    }
}


private data class FortuneProfile(val name:String,val overview:String,val love:String,val work:String,val wellbeing:String,val advice:String)
private val monthlyFortunes=listOf(
FortuneProfile("فروردین","آغاز چرخه‌ای تازه برای بازتعریف هدف‌هاست. انرژی شروع بالاست، اما نتیجه زمانی می‌ماند که برنامه را مرحله‌به‌مرحله پیش ببری.","در رابطه‌ها صریح‌تر حرف بزن؛ گفت‌وگوی آرام می‌تواند فاصله‌ای قدیمی را کم کند. مجردها به شناخت تدریجی فرصت بدهند.","برای شروع پروژه یا یادگیری مهارت تازه مناسب است. پیش از خرج بزرگ، بودجه و زمان لازم را بنویس.","از شتاب‌زدگی و کم‌خوابی دوری کن؛ پیاده‌روی و نظم خواب به حفظ انرژی کمک می‌کند.","یک هدف مهم انتخاب کن و برای آن سه قدم کوچک تعیین کن."),
FortuneProfile("اردیبهشت","ماه تثبیت و ساختن پایه‌های محکم است. به جای تغییر ناگهانی، روی چیزی که شروع کرده‌ای تمرکز کن.","ثبات و توجه‌های کوچک اثر بیشتری از وعده‌های بزرگ دارند. درباره توقعات مالی و عاطفی شفاف باش.","پیگیری قراردادها، پس‌انداز و سامان‌دادن کارهای نیمه‌تمام برجسته است. تصمیم مالی را با مقایسه گزینه‌ها بگیر.","به بدن فرصت بازیابی بده و برنامه استراحتت را منظم کن.","چیزی را که ارزشمند است حفظ کن، اما از تغییر منطقی نترس."),
FortuneProfile("خرداد","ماه ارتباط، یادگیری و تبادل ایده‌هاست. چند فرصت ممکن است هم‌زمان توجهت را جلب کند؛ اولویت‌بندی کلید موفقیت است.","پیام یا دیداری می‌تواند سوءتفاهمی را روشن کند. به جای حدس‌زدن، سؤال روشن بپرس و خوب گوش بده.","مذاکره، آموزش و همکاری گروهی نتیجه‌بخش‌اند؛ قولی نده که از انجامش مطمئن نیستی.","ذهن شلوغ را با وقفه‌های کوتاه و کاهش استفاده بی‌وقفه از صفحه‌نمایش آرام کن.","پیش از پذیرفتن پیشنهاد تازه، جزئیات و تعهدهایش را بررسی کن."),
FortuneProfile("تیر","توجه به خانه، خانواده و امنیت عاطفی پررنگ می‌شود. میان مراقبت از دیگران و نیازهای خودت تعادل بساز.","زمان مناسبی برای ترمیم دلخوری‌هاست. مرزهای شخصی را محترمانه حفظ کن.","کارهای پشت‌صحنه و برنامه‌ریزی بلندمدت بهتر از ریسک عجولانه جواب می‌دهند. هزینه‌های خانه را بازبینی کن.","به آرامش روانی، خواب کافی و محیط امن اهمیت بده؛ همه مسئولیت‌ها را تنهایی برندار.","درخواست کمک را نشانه ضعف ندان و برای خودت زمان کنار بگذار."),
FortuneProfile("مرداد","ماه دیده‌شدن توانایی‌ها و ابراز خلاقیت است. اعتمادبه‌نفس مفید است، به شرطی که جای شنیدن نظر دیگران را نگیرد.","گرمی و توجه رابطه را زنده می‌کند؛ از رقابت و توقع تأیید دائمی فاصله بگیر.","ارائه ایده و نمایش نمونه‌کار می‌تواند نتیجه‌بخش باشد. موفقیت را با عمل پشتیبانی کن.","فعالیت بدنی منظم انرژی را متعادل می‌کند؛ فشار بیش از حد به خودت وارد نکن.","توانایی‌ات را نشان بده، اما سهم دیگران را هم به رسمیت بشناس."),
FortuneProfile("شهریور","ماه اصلاح، نظم و توجه به جزئیات است. کارهای عقب‌افتاده را دسته‌بندی کن و پیشرفت واقعی را معیار بگیر.","با انتقاد تند رابطه را فرسوده نکن. نیازت را مشخص و مهربان بیان کن.","بازبینی حساب‌ها، اصلاح فرایندها و تکمیل کارهای ناقص در اولویت است. جزئیات قرارداد را بخوان.","به نشانه‌های خستگی توجه کن و برنامه‌ای واقع‌بینانه برای استراحت داشته باش.","یک کار نیمه‌تمام را کامل کن؛ لازم نیست همه چیز را یک‌باره اصلاح کنی."),
FortuneProfile("مهر","ماه همکاری، تعادل و تصمیم‌های دوطرفه است. پیشرفت از راه مشارکت و شنیدن دیدگاه‌های متفاوت آسان‌تر می‌شود.","برای روشن‌کردن وضعیت یک رابطه یا حل اختلاف فرصت مناسبی است. انصاف را با نادیده‌گرفتن خواسته‌های خودت اشتباه نگیر.","همکاری، مشتری‌یابی و توافق‌های کاری برجسته‌اند. پیش از امضا، مسئولیت هر طرف را روشن کن.","تعادل میان کار و استراحت را جدی بگیر و از انباشتن تنش دوری کن.","در تصمیم مشترک، منافع خودت و پیامد انتخاب برای دیگران را بسنج."),
FortuneProfile("آبان","ماه تمرکز و کنارزدن ابهام‌هاست. موضوعی که مدتی نادیده گرفته‌ای نیاز به رسیدگی صادقانه دارد.","اعتماد با رفتار پیوسته ساخته می‌شود. از آزمودن طرف مقابل دوری کن و درباره نگرانی‌ها حرف بزن.","پژوهش، بررسی داده‌ها و حل مسئله‌های پیچیده نتیجه می‌دهد. ریسک مالی مبهم را نپذیر.","فشارهای درونی را انکار نکن؛ نوشتن افکار یا صحبت با فردی قابل اعتماد کمک می‌کند.","واقعیت را همان‌طور که هست ببین و سپس تصمیم بگیر."),
FortuneProfile("آذر","ماه گسترش افق‌ها، تجربه تازه و یادگیری است. سفر یا آشنایی با دیدگاه جدید می‌تواند الهام‌بخش باشد.","رابطه به فضای تنفس و تجربه مشترک نیاز دارد. آزادی را با بی‌توجهی اشتباه نگیر.","برای توسعه بازار و آموزش مناسب است. پیش از هزینه‌کردن برای فرصت تازه، بازده واقعی را بسنج.","تحرک و حضور در فضای باز حال‌وهوایت را بهتر می‌کند؛ مراقب پراکندگی انرژی باش.","یک تجربه تازه انتخاب کن، اما تعهدهای فعلی را نیمه‌کاره رها نکن."),
FortuneProfile("دی","ماه مسئولیت‌پذیری، هدف‌گذاری و ساختن اعتبار است. نتیجه‌های بزرگ با انضباط و استمرار به دست می‌آیند.","به جای فرض‌کردن اینکه دیگران نیازهایت را می‌دانند، درباره زمان و توجه موردنیازت صحبت کن.","برای برنامه مالی و پیگیری هدف‌های شغلی مناسب است. از پذیرش بار بیش از توان بپرهیز.","کار زیاد را با ارزشمندی خودت یکی نکن؛ استراحت بخشی از موفقیت است.","برای هدف اصلی‌ات زمان ثابت هفتگی تعیین کن و پیشرفت را ثبت کن."),
FortuneProfile("بهمن","ماه نوآوری، استقلال و نگاه متفاوت است. ایده‌ای غیرمعمول می‌تواند مفید باشد اگر آن را با واقعیت آزمایش کنی.","دوستی و گفت‌وگوی فکری به رابطه جان می‌دهد؛ حضور عاطفی و توجه عملی را فراموش نکن.","فناوری، شبکه‌سازی و روش‌های تازه کارکردن برجسته‌اند. پیش از کنارگذاشتن روش قدیمی، آزمایش کوچک انجام بده.","به ریتم خواب و فاصله‌گرفتن از شلوغی دیجیتال توجه کن.","ایده متفاوتت را در مقیاس کوچک امتحان کن و از بازخورد واقعی استفاده کن."),
FortuneProfile("اسفند","ماه جمع‌بندی، رهاکردن بارهای اضافه و آماده‌شدن برای چرخه تازه است. احساسات را جدی بگیر، اما تصمیم را بی‌پایان عقب نینداز.","بخشش و همدلی می‌تواند رابطه را نرم‌تر کند؛ با این حال مرز سالم را حفظ کن.","حساب کارهای انجام‌شده را ببند، تعهدها را مرور کن و برای مرحله بعد برنامه بساز.","به استراحت، آرامش ذهن و کاهش فشارهای انباشته اهمیت بده.","آنچه تمام شده را با احترام ببند و برای شروع بعدی فضا ایجاد کن.")
)
private val animalFortunes=listOf(
FortuneProfile("موش","سال برنامه‌ریزی هوشمند و استفاده از فرصت‌های کوچک است. سرعت عمل مزیت توست، اما تصمیم عجولانه انرژی‌ات را پراکنده می‌کند.","توجه به جزئیات و گفت‌وگوی صادقانه اعتماد می‌سازد. از چندپهلو حرف‌زدن دوری کن.","شبکه ارتباطی و مدیریت منابع به کمکت می‌آید. درآمد و هزینه را ثبت کن.","ذهن پرمشغله را با خواب منظم و وقفه‌های کوتاه آرام کن.","فرصت‌ها را یادداشت کن و فقط دو مورد را با برنامه دنبال کن."),
FortuneProfile("گاو","سال پایداری و پیشرفت آهسته اما قابل اتکاست. تلاش پیوسته بیشتر از حرکت نمایشی نتیجه می‌دهد.","وفاداری و ثبات نقطه قوت توست؛ انعطاف و ابراز احساسات را نیز فراموش نکن.","پس‌انداز و تکمیل پروژه‌های بلندمدت مناسب است. از لجاجت در مذاکره بپرهیز.","به استراحت منظم در کنار کار سخت توجه کن.","پیشرفت را هفتگی بسنج و در صورت نیاز روش را اصلاح کن."),
FortuneProfile("ببر","سال جسارت و تصمیم‌های بزرگ است، اما شجاعت با سنجیدن پیامدها همراه می‌شود. رقابت را به همکاری تبدیل کن.","شور و جذابیت تو بالاست؛ به نیاز طرف مقابل و پرهیز از واکنش تند توجه کن.","برای رهبری و آغاز پروژه مناسب است. ریسک را مرحله‌ای کن و پشتوانه مالی داشته باش.","انرژی زیاد را با فعالیت بدنی و زمان بازیابی متعادل کن.","پیش از تصمیم بزرگ، یک سناریوی جایگزین آماده داشته باش."),
FortuneProfile("خرگوش","سال آرام‌سازی فضا، تقویت پیوندها و رشد تدریجی است. دیپلماسی راه‌گشاست، به شرط آنکه از تصمیم‌گیری فرار نکنی.","مهربانی رابطه را عمیق‌تر می‌کند. خواسته‌هایت را روشن بیان کن و از راضی نگه‌داشتن همه خسته نشو.","همکاری‌های آرام و دقیق بهتر از رقابت پرتنش جواب می‌دهند. توافق‌ها را روشن نگه دار.","برای آرامش ذهن و دوری از تنش‌های فرساینده وقت بگذار.","برای موضوع مهم، زمان تصمیم مشخص تعیین کن."),
FortuneProfile("اژدها","سال بلندپروازی و دیده‌شدن است. ظرفیت شروع بزرگ وجود دارد، اما استمرار و جزئیات نتیجه را می‌سازند.","گرمای حضور تو اثرگذار است؛ رابطه را صحنه اثبات قدرت نکن و به برابری توجه کن.","برای توسعه کسب‌وکار و مسئولیت تازه مناسب است. تیم و منابع لازم را فراهم کن.","فشار هدف‌های بزرگ را با استراحت و تقسیم کار مدیریت کن.","یک هدف بلند انتخاب کن و آن را به مرحله‌های قابل سنجش بشکن."),
FortuneProfile("مار","سال بینش، صبر و حرکت حساب‌شده است. پیش از آشکارکردن برنامه‌ها، اطلاعات را کامل کن و از تحلیل بیش از حد دوری کن.","عمق عاطفی می‌تواند پیوندی محکم بسازد؛ شک و سکوت طولانی را جای گفت‌وگوی شفاف ننشان.","پژوهش، مذاکره و تصمیم‌های دقیق مالی برجسته‌اند. پیشنهادهای مبهم را با احتیاط بررسی کن.","خلوت و تمرکز مفید است، اما انزوا و نگرانی مداوم را جایگزین ارتباط سالم نکن.","به شهودت گوش بده، سپس آن را با شواهد و واقعیت بررسی کن."),
FortuneProfile("اسب","سال حرکت، تجربه و استقلال است. فرصت‌های تازه زیاد می‌شوند؛ انتخاب مسیر مهم‌تر از سرعت است.","رابطه به صداقت و فضای شخصی نیاز دارد. درباره تعهد و انتظارها زودتر گفت‌وگو کن.","سفر کاری، فروش و فعالیت پویا می‌تواند رشد ایجاد کند. زمان و هزینه را حساب کن.","مراقب خستگی ناشی از برنامه فشرده باش.","قبل از شروع مسیر تازه، مقصد و معیار موفقیت را مشخص کن."),
FortuneProfile("بز","سال خلاقیت، همدلی و تقویت امنیت درونی است. با حمایت درست می‌توانی ایده‌ها را به نتیجه برسانی.","لطافت تو ارزشمند است؛ نیازهایت را پنهان نکن و مسئولیت احساس دیگران را یک‌تنه بر دوش نگیر.","کار هنری و پروژه گروهی فرصت‌سازند. ارزش زمان و مهارتت را دست‌کم نگیر.","محیط آرام و ارتباط‌های امن به تعادل تو کمک می‌کنند.","برای ایده‌ات یک خروجی کوچک و واقعی بساز و ارائه کن."),
FortuneProfile("میمون","سال خلاقیت، یادگیری سریع و حل مسئله است. ذهن چابک تو فرصت‌ها را می‌بیند، اما پراکندگی مانع تکمیل کارها می‌شود.","شوخ‌طبعی پیوند می‌سازد؛ در موضوع جدی، احساسات طرف مقابل را سبک نشمار.","فناوری، تجارت و مذاکره میدان مناسبی است. پیش از شروع پروژه تازه، کارهای قبلی را تمام کن.","برای تمرکز، زمان‌های بدون حواس‌پرتی در نظر بگیر.","هر بار فقط یک پروژه اصلی را تا مرحله ارائه پیش ببر."),
FortuneProfile("خروس","سال نظم، مهارت و دیده‌شدن کیفیت کار است. دقت تو مزیت است، اما سخت‌گیری بیش از حد رابطه را فرسوده می‌کند.","صداقت و وفاداری مهم‌اند؛ انتقاد را با لحنی مهربان مطرح کن.","بهبود کیفیت و ارائه حرفه‌ای جایگاهت را تقویت می‌کند. موفقیت را با همکاری پایدار بساز.","بین مسئولیت و استراحت توازن ایجاد کن.","کیفیت را حفظ کن، اما برای تمام‌کردن کار ضرب‌الاجل بگذار."),
FortuneProfile("سگ","سال تعهد، اعتماد و ساختن رابطه‌های قابل اتکاست. مراقب باش بار همه را به دوش نکشی.","وفاداری با گفت‌وگوی صریح کامل می‌شود. دلخوری را پیش از انباشته‌شدن مطرح کن.","همکاری بلندمدت نتیجه می‌دهد. شرایط کاری و مرز مسئولیت‌ها را روشن نگه دار.","برای خودت نیز همان مراقبتی را در نظر بگیر که به دیگران می‌دهی.","به تعهد مهم وفادار بمان، اما مسئولیت اضافی را بی‌بررسی نپذیر."),
FortuneProfile("خوک","سال بهره‌بردن از دستاوردها، سخاوت و لذت متعادل است. خوش‌بینی کمک‌کننده است؛ در خرج و اعتماد سنجیده عمل کن.","گرمی و بخشندگی رابطه را شیرین می‌کند؛ انتظار ناگفته و فداکاری یک‌طرفه را کنار بگذار.","برای تثبیت درآمد و تبدیل مهارت به منفعت مناسب است. پیش از خرید سقف هزینه تعیین کن.","لذت و استراحت را با عادت‌های سالم همراه کن.","از موفقیت‌ها لذت ببر، اما بخشی از منابع را برای آینده کنار بگذار.")
)
@Composable private fun ForecastContent(title:String,birth:LocalDate) {
    val isYear=title=="فال سالانه"
    var selectedMonth by remember { mutableIntStateOf(toJalali(LocalDate.now()).second) }
    var selectedAnimal by remember(birth) { mutableStateOf(animalFor(birth).substringBefore(" ")) }
    var menu by remember { mutableStateOf(false) }
    val months=persianMonths
    val current=if(isYear) animalFortunes.first{it.name==selectedAnimal} else monthlyFortunes[selectedMonth-1]
    Column(verticalArrangement=Arrangement.spacedBy(12.dp)) {
        Card(colors=CardDefaults.cardColors(containerColor=Color(0xFFEDE5D8)),shape=RoundedCornerShape(20.dp)) {
            Column(Modifier.fillMaxWidth().padding(16.dp),verticalArrangement=Arrangement.spacedBy(8.dp)) {
                Text(if(isYear) "فال سال بر اساس حیوان سال تولد" else "فال ماه‌های سال شمسی",color=Gold,fontSize=18.sp,fontWeight=FontWeight.Bold)
                Text(if(isYear) "حیوان سال تولدت را انتخاب کن تا تعبیر اختصاصی همان نماد را ببینی." else "ماه موردنظرت را انتخاب کن؛ هر ماه تعبیر جداگانه دارد.",color=Muted,fontSize=12.sp,lineHeight=19.sp)
                Box {
                    OutlinedButton(onClick={menu=true},modifier=Modifier.fillMaxWidth()) { Text(if(isYear) selectedAnimal else months[selectedMonth-1],color=Ink) }
                    DropdownMenu(expanded=menu,onDismissRequest={menu=false}) {
                        (if(isYear) animalFortunes.map{it.name} else months).forEachIndexed { index,item ->
                            DropdownMenuItem(text={Text(item)},onClick={if(isYear) selectedAnimal=item else selectedMonth=index+1;menu=false})
                        }
                    }
                }
            }
        }
        Text(if(isYear) "فال سال ${current.name}" else "فال ماه ${current.name}",color=Gold,fontWeight=FontWeight.Bold,fontSize=21.sp)
        Text(current.overview,color=Ink,fontSize=15.sp,lineHeight=27.sp)
        ForecastSection("عشق و روابط","♡",current.love)
        ForecastSection("کار و امور مالی","◈",current.work)
        ForecastSection("حال خوب و تندرستی","✧",current.wellbeing)
        ForecastSection("پیام و پیشنهاد این دوره","☼",current.advice)
        Text("این مطالب طالع‌بینی نمادین و برای سرگرمی و خوداندیشی‌اند؛ پیش‌بینی قطعی یا مبنای تصمیم مالی و پزشکی نیستند.",color=Muted,fontSize=11.sp,lineHeight=18.sp)
    }
}
@Composable private fun ForecastSection(title:String,icon:String,body:String) {
    Card(colors=CardDefaults.cardColors(containerColor=Panel),shape=RoundedCornerShape(16.dp)) {
        Column(Modifier.fillMaxWidth().padding(15.dp),verticalArrangement=Arrangement.spacedBy(7.dp)) {
            Text("$icon  $title",color=Gold,fontWeight=FontWeight.Bold,fontSize=15.sp)
            Text(body,color=Ink,fontSize=14.sp,lineHeight=25.sp)
        }
    }
}
@Composable private fun Detail(title:String,sign:Zodiac,birth:LocalDate,today:LocalDate,birthHour:String,birthMinute:String,birthCity:String,birthTimeZone:String,back:()->Unit) {
    Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(18.dp)) {
        TextButton(onClick=back){Text("→ بازگشت",color=Gold)}
        val body=when(title) {
            "فال روزانه"->messages[Math.floorMod(today.toEpochDay().toInt()+zodiac.indexOf(sign)*13,messages.size)]+"\n\nدر کار و تصمیم‌ها کیفیت را به سرعت ترجیح بده. در روابط، شنیدن فعال می‌تواند نتیجه بهتری از پاسخ فوری داشته باشد."
            "فال ماهانه"->"چشم‌انداز نمادین ماه برای نشان "+sign.name+":\n\n"+when(sign.element) {
                "آتش"->"انرژی و اشتیاق می‌تواند موتور حرکتت باشد. مراقب تصمیم‌های عجولانه باش و پیش از شروع تعهد تازه، زمان و توانت را بسنج."
                "خاک"->"ماه مناسبی برای نظم‌دادن به برنامه‌ها و توجه به جزئیات است. پیشرفت آهسته اما پیوسته را دست‌کم نگیر."
                "هوا"->"ارتباط، یادگیری و تبادل ایده‌ها پررنگ می‌شوند. حرف‌ها را روشن بیان کن و برای شنیدن دیدگاه متفاوت آماده باش."
                else->"به احساسات و نیازهای درونی توجه کن، اما تصمیم‌های مهم را تنها بر پایه حال‌وهوای لحظه‌ای نگیر."
            }+"\n\nپیشنهاد ماه: یک هدف کوچک و قابل اندازه‌گیری انتخاب کن."
            "فال سالانه"->"چشم‌انداز نمادین سال برای "+sign.name+":\n\n"+when(sign.element) {
                "آتش"->"سال تمرین تبدیل انگیزه به استمرار است. پروژه‌ها را مرحله‌بندی کن و انرژی‌ات را روی چند اولویت محدود متمرکز نگه دار."
                "خاک"->"سال ساختن پایه‌های محکم است. برنامه مالی و کاری واقع‌بینانه، مراقبت از روابط و یادگیری مهارت تازه می‌توانند محورهای خوبی باشند."
                "هوا"->"سال گسترش ارتباط‌ها و ایده‌هاست. فرصت‌های تازه را بررسی کن، اما پیش از تعهد، اطلاعات و جزئیات را بسنج."
                else->"سال توجه به تعادل عاطفی و مرزبندی سالم است. برای خودت زمان بگذار و در کنار همدلی، نیازهایت را نیز جدی بگیر."
            }+"\n\nاین متن الهام‌بخش و نمادین است، نه پیش‌بینی قطعی آینده."
            "ماه و تقویم قمری"->moonFor(today)+"\nسن نجومی ماه: "+String.format(Locale.US,"%.2f",moonAge(today))+" روز\nفاز با مدل نجومی محاسبه شده است؛ زمان طلوع و غروب در این بخش نمایش داده نمی‌شود."
            "حیوان سال"->animalFor(birth)+"\nاین نماد بر اساس تقویم قمری چینی و مرز سال نوی آن محاسبه می‌شود."
            "چارت تولد"->"نقشه موقعیت خورشید، ماه و سیارات بر اساس زمان تولد و منطقه زمانی ثبت‌شده."
            "فال تاروت"->"یک کارت از مجموعه ۷۸تایی تاروت انتخاب کن تا تعبیر کامل آن را ببینی."
            "سازگاری دو نفر"->"نوع رابطه و تاریخ تولد نفر دوم را وارد کن تا تحلیل نمادین نمایش داده شود."
            "فال حافظ"->"نیت کن، موضوع نیت را انتخاب کن و مهر حافظ را لمس کن تا یک غزل همراه با خلاصه معنایی و تعبیر نمادین دریافت کنی."
            "فال عشق"->"مهربانی زمانی معنا پیدا می‌کند که با احترام و مرزبندی سالم همراه باشد. اگر حرفی ناگفته مانده، گفت‌وگویی آرام پیدا کن."
            "فال شانس"->"عدد نمادین امروز: "+(Math.floorMod(today.dayOfYear,9)+1)+"\nرنگ نمادین: بنفش کهکشانی\nاین موارد صرفاً برای سرگرمی‌اند."
            else->"این بخش در نسخه‌های بعدی کامل‌تر می‌شود."
        }
        when(title) {
            "فال ماهانه","فال سالانه" -> ForecastContent(title,birth)
            "سازگاری دو نفر" -> CompatibilityContent(birth)
            "چارت تولد" -> BirthChartContent(birth,birthHour,birthMinute,birthCity,birthTimeZone)
            "فال حافظ" -> HafezContent()
            "فال تاروت" -> TarotContent()
            else -> Card(colors=CardDefaults.cardColors(containerColor=Color(0xFFFFFFFF)),shape=RoundedCornerShape(22.dp)){Column(Modifier.padding(20.dp)){Text(title,color=Gold,fontSize=22.sp,fontWeight=FontWeight.Bold);Spacer(Modifier.height(14.dp));Text(body,color=Color(0xFF302B3D),fontSize=15.sp,lineHeight=28.sp)}}
        }
    }
}



private fun hafezInterpretation(poem:HafezPoem,intention:String):String {
    val source=(poem.meaning+" "+poem.verses).lowercase()
    fun hasAny(vararg words:String)=words.any { source.contains(it) }
    val theme=when {
        hasAny("وصال","فراق","جدایی","دیدار","هجر","یار","معشوق","عاشق","دلدار")->"عشق و دلتنگی"
        hasAny("صبر","رنج","بلا","دشواری","غم","اندوه","طوفان","محنت")->"صبر در دشواری"
        hasAny("ریا","سالوس","زاهد","تظاهر","خرقه","خانقاه","واعظ")->"صداقت و دوری از ظاهرسازی"
        hasAny("بهار","گل","بلبل","نسیم","خزان","صبح","سحر")->"فرصت و تازگی"
        hasAny("راز","سر","نهان","آگاه","خرد","عقل","دانش")->"شناخت و روشن‌شدن حقیقت"
        hasAny("بخت","اقبال","دولت","طالع","ستاره","چرخ")->"بخت و دگرگونی روزگار"
        hasAny("سفر","راه","منزل","کاروان","رهرو","مقصد")->"مسیر و انتخاب"
        hasAny("می","ساقی","مستی","خرابات","مغان","شاد")->"رهایی از قیدها و شادی"
        hasAny("وفا","پیمان","عهد","جفا","بی‌وفا","مهربان")->"وفاداری و اعتماد"
        else->"تأمل در خواسته و نیت"
    }
    val readings=when(theme) {
        "عشق و دلتنگی"->listOf("این غزل از کشش قلبی و فاصله‌ای می‌گوید که هنوز در ذهن تو زنده است. عجله برای گرفتن پاسخ نکن؛ ارزش رابطه را از رفتار دوطرفه و آمادگی برای نزدیک‌شدن بسنج.","در تصویر این غزل، عشق با انتظار و آزمون همراه است. اگر چشم‌انتظار کسی هستی، تنها به وعده تکیه نکن؛ نشانه اصلی توجه و قدم واقعی اوست.","غزل یادآوری می‌کند که دلبستگی بدون آرامش فرسوده‌کننده می‌شود. احساست را انکار نکن، اما عزت‌نفس و مرزهای خودت را هم نگه دار.")
        "صبر در دشواری"->listOf("مضمون غزل عبور از تنگنا را با شکیبایی پیوند می‌دهد. مسئله سنگین را به چند گام کوچک تقسیم کن و برای کمک‌گرفتن تردید نداشته باش.","این فال دعوت به دوام‌آوردن آگاهانه است، نه تحمل بی‌پایان. ببین کدام بخش شرایط در اختیار توست و انرژی‌ات را همان‌جا خرج کن.","پیام شعر آن است که وضعیت امروز تمام داستان نیست. از تصمیم ناگهانی در اوج ناراحتی پرهیز کن و پس از روشن‌شدن اطلاعات دوباره ارزیابی کن.")
        "صداقت و دوری از ظاهرسازی"->listOf("غزل میان ظاهر و حقیقت تفاوت می‌گذارد. در موضوع نیتت، به حرف‌های زیبا کمتر و به رفتار ثابت و قابل سنجش بیشتر توجه کن.","پیام شعر رهاشدن از قضاوت دیگران و بازگشت به صداقت درونی است. تصمیمی بگیر که بتوانی با وجدان خودت درباره‌اش راحت باشی.","این فال هشدار می‌دهد پنهان‌کردن حقیقت مسئله را پیچیده‌تر می‌کند. راه روشن‌تر، گفت‌وگوی بی‌پرده اما محترمانه است.")
        "فرصت و تازگی"->listOf("تصویرهای طبیعت در این غزل یادآور گذرا بودن فرصت‌هاست. اگر کاری را عقب انداخته‌ای، همین حالا یک قدم عملی و کوچک بردار.","این فال از نو شدن فضا و بازشدن دریچه‌ای تازه می‌گوید. برای دیدن فرصت، از عادت یا دلخوری کهنه کمی فاصله بگیر.","پیام غزل لذت‌بردن از لحظه همراه با دوراندیشی است. شادی را به آینده نامعلوم موکول نکن، اما مسئولیت‌های مهم را نیز فراموش نکن.")
        "شناخت و روشن‌شدن حقیقت"->listOf("غزل تو را به مکث و دیدن لایه پنهان ماجرا دعوت می‌کند. پیش از نتیجه‌گیری، اطلاعات ناقص را کامل کن و میان ترس و واقعیت فرق بگذار.","پیام فال جست‌وجوی پاسخ بیرون از هیاهوست. نظر فردی آگاه و بی‌طرف را بشنو، اما تصمیم نهایی را با بررسی خودت بگیر.","این شعر بر آگاهی به‌جای شتاب تأکید دارد. شاید پاسخ با پرسیدن یک سؤال درست یا بررسی جزئیات نادیده روشن شود.")
        "بخت و دگرگونی روزگار"->listOf("غزل از تغییرپذیری روزگار می‌گوید؛ نه موفقیت همیشگی است و نه دشواری ابدی. برای فرصت احتمالی آماده باش، اما همه چیز را به شانس واگذار نکن.","پیام فال انعطاف در برابر تغییر است. اگر برنامه‌ای طبق انتظار پیش نرفته، مسیر جایگزین را بررسی کن.","این غزل یادآوری می‌کند زمان‌بندی همیشه مطابق میل ما نیست. سهم خودت را انجام بده و نتیجه را با واقع‌بینی بپذیر.")
        "مسیر و انتخاب"->listOf("تصویر راه و سفر در غزل به تصمیمی اشاره می‌کند که نیازمند جهت روشن است. مقصد را مشخص کن و مراقب باش با هر مانع مسیرت را عوض نکنی.","این فال می‌گوید حرکت بدون شناخت مقصد خسته‌کننده است. پیش از انتخاب، ببین کدام راه با ارزش‌ها و توان واقعی تو هماهنگ‌تر است.","پیام شعر توجه به همراهان و نشانه‌های مسیر است. از تجربه افراد قابل اعتماد استفاده کن، ولی مسئولیت انتخاب را به دیگران نسپار.")
        "رهایی از قیدها و شادی"->listOf("غزل دعوت به سبک‌ترشدن و رهاکردن سخت‌گیری‌های بی‌فایده دارد. شادی را در چیزهای ساده پیدا کن، بی‌آنکه مسئولیت‌های مهم را نادیده بگیری.","پیام فال فاصله‌گرفتن از قضاوت‌های فرساینده است. ببین کدام محدودیت از ترس یا عادت آمده و آیا هنوز ضرورتی دارد.","این شعر از گشودگی و تجربه زندگی می‌گوید. فرصتی برای تجدید انرژی بساز و از افراط در تصمیم یا خرج دوری کن.")
        "وفاداری و اعتماد"->listOf("غزل اعتماد را موضوعی جدی می‌بیند. در نیتت، به قولی تکیه کن که در عمل هم پشتیبانی شده باشد.","پیام فال ترمیم اعتماد از راه رفتار پیوسته است. اگر دلخوری وجود دارد، درباره اتفاق مشخص حرف بزن نه اینکه شخصیت یکدیگر را قضاوت کنید.","این غزل یادآوری می‌کند وفاداری یک‌طرفه کافی نیست. رابطه سالم به احترام، مسئولیت‌پذیری و تلاش هر دو طرف نیاز دارد.")
        else->listOf("این غزل بیش از آنکه پاسخ آماده بدهد، آینه‌ای برای نیت توست. ببین کدام تصویر یا بیت با وضعیت واقعی‌ات پیوند دارد.","پیام فال روشن‌کردن خواسته اصلی است. مسئله را در یک جمله بنویس و مشخص کن چه چیزی در اختیار توست و چه چیزی نیست.","این شعر دعوت به بازنگری است؛ پاسخ را از یک نشانه قطعی انتظار نداشته باش. واقعیت‌ها، تجربه و آرامش خودت را کنار هم بگذار.")
    }
    val index=Math.floorMod(poem.id*31+poem.meaning.hashCode(),readings.size)
    val context=when(intention) {
        "عشق و رابطه"->"در نیت عاطفی: به احترام متقابل، گفت‌وگوی روشن و رفتار واقعی توجه کن."
        "کار و پول"->"در نیت کاری و مالی: پیش از تعهد یا هزینه، اطلاعات و پیامدها را بررسی کن."
        "تصمیم مهم"->"برای تصمیم پیش رو: گزینه‌ها را بنویس و پیامد کوتاه‌مدت و بلندمدت هرکدام را بسنج."
        else->"برای نیت کلی: این برداشت را با شرایط واقعی خودت تطبیق بده و از آن برای تأمل استفاده کن."
    }
    val poemSpecificLine=poem.meaning.replace('\n',' ').trim().take(180)
    val poemReference=if(poemSpecificLine.isBlank()) "مضمون ابیات انتخاب‌شده" else "«"+poemSpecificLine+(if(poem.meaning.length>180) "…" else "")+"»"
    return "با توجه به مضمون همین غزل "+poemReference+"، محور فال تو «"+theme+"» است.\n\n"+readings[index]+"\n\n"+context
}
@Composable private fun HafezContent() {
    val context=LocalContext.current
    val poems=remember(context) { loadHafezPoems(context) }
    var chosen by remember { mutableStateOf<HafezPoem?>(null) }
    var intention by remember { mutableStateOf("عمومی") }
    var intentionMenu by remember { mutableStateOf(false) }
    val haptic=LocalHapticFeedback.current
    Column(verticalArrangement=Arrangement.spacedBy(14.dp)) {
        Card(colors=CardDefaults.cardColors(containerColor=Color(0xFFEDE5D8)),shape=RoundedCornerShape(22.dp)) {
            Column(Modifier.fillMaxWidth().padding(20.dp),horizontalAlignment=Alignment.CenterHorizontally) {
                Text("فال حافظ با نیت تو",color=Gold,fontSize=20.sp,fontWeight=FontWeight.Bold)
                Text("چند لحظه آرام باش و نیت کن. موضوع نیتت را انتخاب کن، سپس انگشتت را روی مهر حافظ بگذار.",color=Color(0xFF5F5868),textAlign=TextAlign.Center,fontSize=13.sp,lineHeight=22.sp)
                Spacer(Modifier.height(10.dp))
                Box {
                    OutlinedButton(onClick={intentionMenu=true},modifier=Modifier.fillMaxWidth()) { Text("موضوع نیت: "+intention+"  ▾") }
                    DropdownMenu(expanded=intentionMenu,onDismissRequest={intentionMenu=false}) {
                        listOf("عمومی","عشق و رابطه","کار و پول","تصمیم مهم").forEach { item ->
                            DropdownMenuItem(text={Text(item)},onClick={intention=item;intentionMenu=false})
                        }
                    }
                }
                Spacer(Modifier.height(8.dp))
                Card(modifier=Modifier.size(154.dp).clickable {
                    haptic.performHapticFeedback(HapticFeedbackType.LongPress)
                    chosen=poems.randomOrNull()
                },colors=CardDefaults.cardColors(containerColor=Color(0xFFE6D9C3)),shape=RoundedCornerShape(100.dp)) {
                    Box(Modifier.fillMaxSize(),contentAlignment=Alignment.Center) {
                        Column(horizontalAlignment=Alignment.CenterHorizontally) {
                            Text("☝",fontSize=36.sp)
                            Text("مهر حافظ",color=Gold,fontWeight=FontWeight.Bold,fontSize=18.sp)
                            Text("برای گرفتن فال لمس کن",color=Ink,fontSize=10.sp)
                        }
                    }
                }
                Text(if(poems.isEmpty()) "مجموعه شعر در دسترس نیست؛ لطفاً برنامه را به‌روزرسانی کن." else "از میان ${poems.size} غزل ذخیره‌شده، یکی به‌صورت تصادفی انتخاب می‌شود.",color=Color(0xFF6D6675),fontSize=11.sp)
            }
        }
        chosen?.let { poem ->
            Card(colors=CardDefaults.cardColors(containerColor=Color(0xFFFFFFFF)),shape=RoundedCornerShape(20.dp)) {
                Column(Modifier.fillMaxWidth().padding(18.dp),verticalArrangement=Arrangement.spacedBy(12.dp)) {
                    Text(poem.title,color=Gold,fontWeight=FontWeight.Bold,fontSize=18.sp)
                    Text(poem.verses,color=Color(0xFF302B3D),fontSize=14.sp,lineHeight=29.sp)
                    Divider(color=Color(0xFFD8CCBA))
                    Text("معنای این غزل",color=Gold,fontWeight=FontWeight.Bold)
                    Text(if(poem.meaning.isBlank()) "برای این غزل هنوز خلاصهٔ معنایی ثبت نشده است." else poem.meaning,color=Color(0xFF443C4F),fontSize=13.sp,lineHeight=24.sp)
                    Text("تعبیر اختصاصی این غزل و نیت تو",color=Gold,fontWeight=FontWeight.Bold)
                    Text(hafezInterpretation(poem,intention),color=Color(0xFF443C4F),fontSize=13.sp,lineHeight=24.sp)
                    Text("منبع متن: گنجور · ${poem.source}",color=Color(0xFF6D6675),fontSize=10.sp)
                    TextButton(onClick={chosen=null}) { Text("گرفتن فال تازه",color=Gold) }
                }
            }
        }
    }
}

@Composable private fun Tile(title:String,sub:String,modifier:Modifier=Modifier,icon:String="✦",onClick:()->Unit) {
    Card(
        modifier=modifier.clickable{onClick()},
        colors=CardDefaults.cardColors(containerColor=Panel),
        shape=RoundedCornerShape(20.dp),
        elevation=CardDefaults.cardElevation(defaultElevation=1.dp)
    ) {
        Column(Modifier.fillMaxWidth().padding(14.dp),verticalArrangement=Arrangement.spacedBy(7.dp)) {
            Text(icon,color=Color(0xFF8A6C92),fontSize=19.sp)
            Text(title,color=Ink,fontWeight=FontWeight.Bold,fontSize=12.sp,lineHeight=18.sp)
            Text(sub,color=Muted,fontSize=10.sp,lineHeight=16.sp)
        }
    }
}
@Composable private fun FeatureTile(f:Feature,modifier:Modifier=Modifier,onClick:()->Unit) {
    Card(
        modifier=modifier.clickable{onClick()},
        colors=CardDefaults.cardColors(containerColor=Panel),
        shape=RoundedCornerShape(20.dp),
        elevation=CardDefaults.cardElevation(defaultElevation=1.dp)
    ) {
        Row(
            Modifier.fillMaxWidth().padding(horizontal=13.dp,vertical=15.dp),
            verticalAlignment=Alignment.CenterVertically
        ) {
            Box(
                Modifier.size(42.dp).background(Color(0xFFF2ECF3),RoundedCornerShape(15.dp)),
                contentAlignment=Alignment.Center
            ) { Text(f.emoji,fontSize=21.sp) }
            Spacer(Modifier.width(10.dp))
            Column(Modifier.weight(1f),verticalArrangement=Arrangement.spacedBy(3.dp)) {
                Text(f.title,fontWeight=FontWeight.Bold,fontSize=12.sp,color=Ink)
                Text(f.sub,color=Muted,fontSize=10.sp,lineHeight=15.sp)
            }
            Text("‹",color=Gold,fontSize=20.sp)
        }
    }
}
