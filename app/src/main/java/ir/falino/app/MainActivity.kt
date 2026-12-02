package ir.falino.app

import android.os.Bundle
import android.icu.util.Calendar as IcuCalendar
import android.icu.util.TimeZone as IcuTimeZone
import android.icu.util.ULocale
import android.content.Context
import androidx.activity.ComponentActivity
import androidx.activity.enableEdgeToEdge
import androidx.activity.compose.setContent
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
import io.github.cosinekitty.astronomy.*
import kotlin.random.Random

private val Gold = Color(0xFFE7C477)
private val Night = Color(0xFF090B1A)
private val Panel = Color(0xFF171A30)

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent { FalgoshaTheme { FalgoshaApp() } }
    }
}

@Composable private fun FalgoshaTheme(content: @Composable () -> Unit) {
    MaterialTheme(colorScheme = darkColorScheme(primary=Gold,secondary=Color(0xFF8C72D8),background=Night,surface=Panel,onBackground=Color.White,onSurface=Color.White),content=content)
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
    Feature("فال روزانه","پیام امروز ستاره‌ها","☀️"),Feature("فال ماهانه","نگاهی به ماه پیش رو","🌙"),Feature("فال سالانه","چشم‌انداز سال","✨"),
    Feature("ماه و تقویم قمری","فاز و روشنایی ماه","🌘"),Feature("حیوان سال","طالع‌بینی دوازده‌گانه","🐉"),Feature("چارت تولد","نقشه نمادین آسمان","🪐"),
    Feature("سازگاری دو نفر","تحلیل نمادین رابطه دو نفر","💞"),Feature("فال تاروت","یک کارت برای تأمل","🃏"),Feature("فال حافظ","غزل، معنی و تعبیر نیت","📜"),
    Feature("فال عشق","نگاهی به رابطه","💗"),Feature("فال شانس","عدد و رنگ نمادین","🍀"),Feature("پروفایل تولد","اطلاعات شخصی تو","👤")
)

private data class HafezPoem(val title:String,val verses:String,val meaning:String,val source:String)
private fun loadHafezPoems(context:Context):List<HafezPoem> = runCatching {
    val json=context.assets.open("hafez_ghazals.json").bufferedReader().use { it.readText() }
    val array=org.json.JSONObject(json).getJSONArray("poems")
    (0 until array.length()).mapNotNull { i ->
        val item=array.getJSONObject(i)
        val verses=item.optString("text").trim()
        if(verses.isBlank()) null else HafezPoem(
            title=item.optString("title","غزل حافظ"),
            verses=verses,
            meaning=item.optString("summary",""),
            source=item.optString("source","https://ganjoor.net")
        )
    }
}.getOrDefault(emptyList())

private val tarot=listOf(
    "احمق 🃏 — آغاز تازه؛ با ذهنی باز قدم اول را بردار.",
    "جادوگر ✨ — توانایی تبدیل ایده به عمل؛ مهارت‌هایت را به کار بگیر.",
    "کاهنه اعظم 🌙 — درون‌نگری؛ پیش از پاسخ، خوب گوش بده.",
    "امپراتریس 🌿 — رشد، خلاقیت و توجه به چیزهایی که برایت ارزشمندند.",
    "امپراتور 👑 — نظم و مسئولیت‌پذیری؛ برای هدفت چارچوب بساز.",
    "پاپ 🕯️ — یادگیری از تجربه و خرد جمعی؛ راهنمایی قابل اعتماد بجوی.",
    "عاشقان 💞 — انتخابی هماهنگ با ارزش‌های قلبی و تعهد.",
    "ارابه 🏇 — اراده و حرکت؛ تمرکزت را حفظ کن.",
    "قدرت 🦁 — شجاعت همراه با مهربانی و خویشتن‌داری.",
    "گوشه‌نشین 🏔️ — کمی فاصله بگیر و پاسخ را در سکوت جست‌وجو کن.",
    "چرخ سرنوشت 🎡 — تغییر بخشی از زندگی است؛ برای فرصت‌های تازه آماده باش.",
    "عدالت ⚖️ — منصفانه تصمیم بگیر و پیامد انتخاب‌ها را بسنج.",
    "مرد آویخته 🪢 — زاویه دیدت را عوض کن؛ مکث گاهی مفید است.",
    "مرگ 🦋 — پایان نمادین یک مرحله و امکان شروعی تازه؛ نه پیش‌بینی مرگ واقعی.",
    "اعتدال ⚗️ — تعادل و میانه‌روی؛ قدم‌ها را هماهنگ کن.",
    "شیطان 🔥 — وابستگی‌ها و عادت‌های محدودکننده را بازبینی کن.",
    "برج ⚡ — حقیقتی آشکار می‌شود؛ انعطاف‌پذیر بمان و دوباره بساز.",
    "ستاره ⭐ — امید و بازسازی؛ بهبود را با قدمی کوچک آغاز کن.",
    "ماه 🌘 — ابهام و احساسات؛ پیش از نتیجه‌گیری اطلاعات بیشتری جمع کن.",
    "خورشید ☀️ — شفافیت و شادی؛ موفقیت‌های کوچک را ببین.",
    "داوری 📯 — بازنگری گذشته و پاسخ‌گویی به ندای درون.",
    "جهان 🌍 — تکمیل یک چرخه و آمادگی برای مرحله بعد."
)

@Composable private fun FalgoshaApp() {
    var page by remember { mutableStateOf("خانه") }
    var selected by remember { mutableStateOf<String?>(null) }
    val context = LocalContext.current
    val prefs = remember { context.getSharedPreferences("falino_profile", Context.MODE_PRIVATE) }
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
    Column(Modifier.fillMaxSize().background(Brush.verticalGradient(listOf(Color(0xFF17132E),Night,Color(0xFF080A17)))).windowInsetsPadding(WindowInsets.safeDrawing)) {
        Row(Modifier.fillMaxWidth().padding(20.dp),verticalAlignment=Alignment.CenterVertically) {
            Column(Modifier.weight(1f)){Text("فال‌گشا",color=Gold,fontSize=28.sp,fontWeight=FontWeight.Bold);Text("جهانی از نشانه‌ها، برای شناخت بهتر خودت",color=Color(0xFFB8B2D0),fontSize=11.sp)}
            Text("✦",color=Gold,fontSize=32.sp)
        }
        Box(Modifier.weight(1f).fillMaxWidth()) {
            if(selected!=null) Detail(selected!!,sign,birth,today,birthHour,birthMinute,birthCity,birthTimeZone){selected=null}
            else when(page) {"خانه"->Home(sign,birth,today){selected=it};"کشف فال‌ها"->Explore{selected=it};else->Profile(birth,birthHour,birthMinute,birthCity,birthTimeZone,sign) { date,hour,minute,city,timeZone ->
                birth=date; birthHour=hour.toString(); birthMinute=minute.toString(); birthCity=city; birthTimeZone=timeZone
                prefs.edit().putInt("year",date.year).putInt("month",date.monthValue).putInt("day",date.dayOfMonth)
                    .putInt("hour",hour).putInt("minute",minute).putString("city",city).putString("timezone",timeZone).apply()
            }}
        }
        if(selected==null) NavigationBar(containerColor=Color(0xFF101226),contentColor=Gold,windowInsets=WindowInsets(0,0,0,0)) {
            listOf("خانه","کشف فال‌ها","پروفایل").forEach { label ->
                NavigationBarItem(selected=page==label,onClick={page=label},icon={Text(if(label=="خانه")"⌂" else if(label=="کشف فال‌ها")"✧" else "◉")},label={Text(label)})
            }
        }
    }
}
@Composable private fun Home(sign:Zodiac,birth:LocalDate,today:LocalDate,open:(String)->Unit) {
    Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal=16.dp)) {
        Card(colors=CardDefaults.cardColors(containerColor=Color(0xFF242044)),shape=RoundedCornerShape(24.dp)) {
            Column(Modifier.padding(20.dp)) {
                Text("✧  پیام امروز تو",color=Gold);Spacer(Modifier.height(10.dp))
                Text(messages[Math.floorMod(today.toEpochDay().toInt()+zodiac.indexOf(sign)*13,messages.size)],fontSize=17.sp,lineHeight=29.sp)
                Spacer(Modifier.height(12.dp));Text(sign.symbol+" نشان تولد: "+sign.name+"     "+animalFor(birth),color=Color(0xFFC9C2E8),fontSize=12.sp)
                TextButton(onClick={open("فال روزانه")}){Text("مشاهده جزئیات ←",color=Gold)}
            }
        }
        Spacer(Modifier.height(14.dp))
        Row(horizontalArrangement=Arrangement.spacedBy(10.dp)){Tile(moonFor(today),"فاز نجومی ماه",Modifier.weight(1f)){open("ماه و تقویم قمری")};Tile(sign.symbol+" "+sign.name,sign.element,Modifier.weight(1f)){open("چارت تولد")}}
        Spacer(Modifier.height(20.dp));Text("سفر خودشناسی را شروع کن",fontWeight=FontWeight.Bold,fontSize=17.sp);Spacer(Modifier.height(10.dp))
        features.take(8).chunked(2).forEach { row ->
            Row(horizontalArrangement=Arrangement.spacedBy(10.dp)){row.forEach{f->FeatureTile(f,Modifier.weight(1f)){open(f.title)}};if(row.size==1)Spacer(Modifier.weight(1f))}
            Spacer(Modifier.height(9.dp))
        }
        Text("فال‌گشا برای سرگرمی و خوداندیشی طراحی شده است؛ فال‌ها پیش‌بینی قطعی آینده نیستند.",color=Color(0xFF89849F),fontSize=10.sp);Spacer(Modifier.height(16.dp))
    }
}
@Composable private fun Explore(open:(String)->Unit) {
    LazyColumn(Modifier.fillMaxSize().padding(horizontal=16.dp),verticalArrangement=Arrangement.spacedBy(9.dp)) {
        item{Text("همه ابزارهای فال‌گشا",fontSize=21.sp,fontWeight=FontWeight.Bold);Text("بخشی را انتخاب کن",color=Color.LightGray)}
        items(features){f->FeatureTile(f,Modifier.fillMaxWidth()){open(f.title)}}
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
        Text("منطقه زمانی محل تولد",color=Color(0xFFBDB7D4),fontSize=11.sp)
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

@Composable private fun Profile(
    date:LocalDate, hour:String, minute:String, city:String, timeZone:String, sign:Zodiac,
    save:(LocalDate,Int,Int,String,String)->Unit
) {
    val jalaliBirth=remember(date) { toJalali(date) }
    var yearText by remember(date) { mutableStateOf(jalaliBirth.first.toString()) }
    var monthText by remember(date) { mutableStateOf(jalaliBirth.second.toString()) }
    var dayText by remember(date) { mutableStateOf(jalaliBirth.third.toString()) }
    var hourText by remember(hour) { mutableStateOf(hour) }
    var minuteText by remember(minute) { mutableStateOf(minute) }
    var cityText by remember(city) { mutableStateOf(city) }
    var timeZoneText by remember(timeZone) { mutableStateOf(timeZone) }
    var error by remember { mutableStateOf("") }
    var saved by remember { mutableStateOf(false) }
    Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(18.dp),horizontalAlignment=Alignment.CenterHorizontally) {
        Text("پروفایل تولد",fontSize=22.sp,fontWeight=FontWeight.Bold,color=Gold)
        Text("اطلاعات تولدت را وارد کن تا بخش‌های فال‌گشا شخصی‌سازی شوند.",color=Color.LightGray,textAlign=TextAlign.Center)
        Spacer(Modifier.height(18.dp))
        Card(colors=CardDefaults.cardColors(containerColor=Panel),shape=RoundedCornerShape(20.dp)) {
            Column(Modifier.fillMaxWidth().padding(16.dp),verticalArrangement=Arrangement.spacedBy(10.dp)) {
                Text("تاریخ تولد شمسی",color=Gold,fontWeight=FontWeight.SemiBold)
                Row(horizontalArrangement=Arrangement.spacedBy(8.dp)) {
                    OutlinedTextField(value=yearText,onValueChange={yearText=normalizeDigits(it).filter(Char::isDigit).take(4);saved=false},label={Text("سال")},modifier=Modifier.weight(1.2f),singleLine=true)
                    OutlinedTextField(value=monthText,onValueChange={monthText=normalizeDigits(it).filter(Char::isDigit).take(2);saved=false},label={Text("ماه")},modifier=Modifier.weight(1f),singleLine=true)
                    OutlinedTextField(value=dayText,onValueChange={dayText=normalizeDigits(it).filter(Char::isDigit).take(2);saved=false},label={Text("روز")},modifier=Modifier.weight(1f),singleLine=true)
                }
                Text("ساعت تولد (در صورت اطلاع)",color=Gold,fontWeight=FontWeight.SemiBold)
                Row(horizontalArrangement=Arrangement.spacedBy(8.dp)) {
                    OutlinedTextField(value=hourText,onValueChange={hourText=normalizeDigits(it).filter(Char::isDigit).take(2);saved=false},label={Text("ساعت ۰ تا ۲۳")},modifier=Modifier.weight(1f),singleLine=true)
                    OutlinedTextField(value=minuteText,onValueChange={minuteText=normalizeDigits(it).filter(Char::isDigit).take(2);saved=false},label={Text("دقیقه ۰ تا ۵۹")},modifier=Modifier.weight(1f),singleLine=true)
                }
                OutlinedTextField(value=cityText,onValueChange={cityText=it; saved=false},label={Text("شهر محل تولد")},modifier=Modifier.fillMaxWidth(),singleLine=true)
                TimezoneSelector(timeZoneText){timeZoneText=it;saved=false}
                if(error.isNotBlank()) Text(error,color=Color(0xFFFF8B8B),fontSize=12.sp)
                if(saved) Text("اطلاعات تولد ذخیره شد ✓",color=Gold,fontSize=13.sp)
                Button(onClick={
                    val parsed=runCatching {
                        val d=fromJalali(yearText.toInt(),monthText.toInt(),dayText.toInt())
                        val h=hourText.ifBlank { "12" }.toInt()
                        val min=minuteText.ifBlank { "0" }.toInt()
                        require(h in 0..23 && min in 0..59)
                        Triple(d,h,min)
                    }
                    if(parsed.isSuccess) {
                        val v=parsed.getOrThrow(); save(v.first,v.second,v.third,cityText.trim(),timeZoneText)
                        error=""; saved=true
                    } else { error="تاریخ یا ساعت واردشده معتبر نیست؛ نمونه تاریخ شمسی: 1377 / 07 / 21" }
                },modifier=Modifier.fillMaxWidth(),colors=ButtonDefaults.buttonColors(containerColor=Color(0xFF6D55A8))) { Text("ذخیره اطلاعات تولد") }
            }
        }
        Spacer(Modifier.height(16.dp))
        Card(colors=CardDefaults.cardColors(containerColor=Color(0xFF242044)),shape=RoundedCornerShape(20.dp)) {
            Column(Modifier.fillMaxWidth().padding(16.dp)) {
                Text("نمای کلی طالع تو",color=Gold,fontWeight=FontWeight.Bold,fontSize=17.sp)
                Spacer(Modifier.height(8.dp))
                Text(sign.symbol+"  نشان خورشیدی: "+sign.name,fontSize=16.sp)
                Text("عنصر: "+sign.element+"  |  ویژگی نمادین: "+sign.traits,color=Color(0xFFD0CBE1),fontSize=13.sp,lineHeight=22.sp)
                Spacer(Modifier.height(8.dp))
                Text("حیوان سال چینی: "+animalFor(date),color=Gold)
                Text("شهر تولد: "+if(city.isBlank()) "ثبت نشده" else city,color=Color.LightGray,fontSize=12.sp)
                Text("منطقه زمانی: "+timeZone,color=Color.LightGray,fontSize=12.sp)
            }
        }
        Spacer(Modifier.height(14.dp))
        Text("تاریخ تولد با تقویم شمسی وارد می‌شود و در حافظه به تاریخ استاندارد میلادی تبدیل می‌شود. برای محاسبه موقعیت سیارات، منطقه زمانی تولد هم ثبت می‌شود. برای طالع صعودی و خانه‌ها، مختصات دقیق شهر تولد نیز لازم است.",color=Color(0xFFAAA4C1),fontSize=11.sp,lineHeight=19.sp,textAlign=TextAlign.Center)
        Spacer(Modifier.height(24.dp))
    }
}

@Composable private fun GenderSelector(label:String,value:String,onChange:(String)->Unit) {
    var expanded by remember { mutableStateOf(false) }
    Column(verticalArrangement=Arrangement.spacedBy(3.dp)) {
        Text(label,color=Color(0xFFBDB7D4),fontSize=11.sp)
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
    val defaultJalali=remember(defaultBirth) { toJalali(defaultBirth) }
    var firstGender by remember { mutableStateOf("تعیین نشده") }
    var secondGender by remember { mutableStateOf("تعیین نشده") }
    var firstYear by remember(defaultBirth) { mutableStateOf(defaultJalali.first.toString()) }
    var firstMonth by remember(defaultBirth) { mutableStateOf(defaultJalali.second.toString()) }
    var firstDay by remember(defaultBirth) { mutableStateOf(defaultJalali.third.toString()) }
    var secondYear by remember { mutableStateOf("") }
    var secondMonth by remember { mutableStateOf("") }
    var secondDay by remember { mutableStateOf("") }
    var result by remember { mutableStateOf<CompatibilityResult?>(null) }
    var error by remember { mutableStateOf("") }
    Column(verticalArrangement=Arrangement.spacedBy(12.dp)) {
        Card(colors=CardDefaults.cardColors(containerColor=Color(0xFF242044)),shape=RoundedCornerShape(18.dp)) {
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
                Row(horizontalArrangement=Arrangement.spacedBy(8.dp)) {
                    OutlinedTextField(value=firstYear,onValueChange={firstYear=normalizeDigits(it).filter(Char::isDigit).take(4);result=null},label={Text("سال شمسی")},modifier=Modifier.weight(1.2f),singleLine=true)
                    OutlinedTextField(value=firstMonth,onValueChange={firstMonth=normalizeDigits(it).filter(Char::isDigit).take(2);result=null},label={Text("ماه")},modifier=Modifier.weight(1f),singleLine=true)
                    OutlinedTextField(value=firstDay,onValueChange={firstDay=normalizeDigits(it).filter(Char::isDigit).take(2);result=null},label={Text("روز")},modifier=Modifier.weight(1f),singleLine=true)
                }
                TextButton(onClick={
                    firstYear=defaultJalali.first.toString()
                    firstMonth=defaultJalali.second.toString()
                    firstDay=defaultJalali.third.toString()
                    result=null
                }) { Text("قرار دادن تاریخ تولد پروفایل در نفر اول",color=Gold) }
                Divider(color=Color(0xFF51466F))
                Text("نفر دوم",color=Gold,fontWeight=FontWeight.Bold)
                GenderSelector("جنسیت نفر دوم",secondGender){secondGender=it;result=null}
                Row(horizontalArrangement=Arrangement.spacedBy(8.dp)) {
                    OutlinedTextField(value=secondYear,onValueChange={secondYear=normalizeDigits(it).filter(Char::isDigit).take(4);result=null},label={Text("سال شمسی")},modifier=Modifier.weight(1.2f),singleLine=true)
                    OutlinedTextField(value=secondMonth,onValueChange={secondMonth=normalizeDigits(it).filter(Char::isDigit).take(2);result=null},label={Text("ماه")},modifier=Modifier.weight(1f),singleLine=true)
                    OutlinedTextField(value=secondDay,onValueChange={secondDay=normalizeDigits(it).filter(Char::isDigit).take(2);result=null},label={Text("روز")},modifier=Modifier.weight(1f),singleLine=true)
                }
                if(error.isNotBlank()) Text(error,color=Color(0xFFFF8B8B),fontSize=12.sp)
                Button(onClick={
                    val parsed=runCatching {
                        Pair(
                            fromJalali(firstYear.toInt(),firstMonth.toInt(),firstDay.toInt()),
                            fromJalali(secondYear.toInt(),secondMonth.toInt(),secondDay.toInt())
                        )
                    }
                    if(parsed.isFailure) error="تاریخ تولد هر دو نفر را به‌درستی وارد کن."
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
                },modifier=Modifier.fillMaxWidth(),colors=ButtonDefaults.buttonColors(containerColor=Color(0xFF6D55A8))) { Text("مشاهده تحلیل دو نفر") }
            }
        }
        result?.let { r ->
            Card(colors=CardDefaults.cardColors(containerColor=Color(0xFF1B1A35)),shape=RoundedCornerShape(20.dp)) {
                Column(Modifier.fillMaxWidth().padding(18.dp),horizontalAlignment=Alignment.CenterHorizontally,verticalArrangement=Arrangement.spacedBy(8.dp)) {
                    Text(relation,color=Gold,textAlign=TextAlign.Center)
                    Text(firstGender+" · "+r.first.symbol+" "+r.first.name+" · "+jalaliText(r.firstDate),textAlign=TextAlign.Center)
                    Text(secondGender+" · "+r.second.symbol+" "+r.second.name+" · "+jalaliText(r.secondDate),textAlign=TextAlign.Center)
                    Divider(color=Color(0xFF51466F))
                    Text("هماهنگی نمادین",fontSize=13.sp,color=Color.LightGray)
                    Text(r.level,fontSize=27.sp,fontWeight=FontWeight.Bold,color=Gold)
                    Text(r.note,textAlign=TextAlign.Center,lineHeight=24.sp)
                }
            }
        }
        Text("این تحلیل سرگرمی نمادین بر اساس نشان خورشیدی است؛ امتیاز علمی یا پیش‌بینی قطعی رابطه نیست.",color=Color(0xFFAAA4C1),fontSize=11.sp,lineHeight=19.sp)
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
        Card(colors=CardDefaults.cardColors(containerColor=Color(0xFF242044)),shape=RoundedCornerShape(20.dp)) {
            Column(Modifier.fillMaxWidth().padding(16.dp),verticalArrangement=Arrangement.spacedBy(6.dp)) {
                Text("نقشه نجومی تولد",color=Gold,fontWeight=FontWeight.Bold,fontSize=20.sp)
                Text("تاریخ: "+jalaliText(birth)+" · ساعت: "+birthHour.padStart(2,'0')+":"+birthMinute.padStart(2,'0'),color=Color.White)
                Text("منطقه زمانی: "+timeZone,color=Color(0xFFD0CBE1),fontSize=12.sp)
                Text("شهر: "+if(birthCity.isBlank()) "ثبت نشده" else birthCity,color=Color(0xFFD0CBE1),fontSize=12.sp)
            }
        }
        when {
            positions.isFailure -> Text("محاسبه چارت انجام نشد. منطقه زمانی و ساعت تولد را در پروفایل بررسی کن.",color=Color(0xFFFF8B8B),fontSize=13.sp)
            else -> {
                Text("جایگاه خورشید، ماه و سیارات",color=Gold,fontWeight=FontWeight.Bold,fontSize=16.sp)
                positions.getOrThrow().forEach { p ->
                    Card(colors=CardDefaults.cardColors(containerColor=Color(0xFF1B1A35)),shape=RoundedCornerShape(14.dp)) {
                        Row(Modifier.fillMaxWidth().padding(horizontal=14.dp,vertical=11.dp),verticalAlignment=Alignment.CenterVertically) {
                            Text(p.name,modifier=Modifier.weight(1f),fontWeight=FontWeight.Medium)
                            Text(p.sign.symbol+" "+p.sign.name,color=Gold,modifier=Modifier.weight(1f),textAlign=TextAlign.Center)
                            Text(String.format(Locale.US,"%.2f°",p.degreeInSign),color=Color(0xFFD0CBE1),modifier=Modifier.weight(0.7f),textAlign=TextAlign.End)
                        }
                    }
                }
            }
        }
        Text("موقعیت‌ها با Astronomy Engine محاسبه می‌شوند؛ دقت مدل سیارات در حدود یک دقیقه قوسی گزارش شده است. تفسیر طالع‌بینی جنبه نمادین و سرگرمی دارد.",color=Color(0xFFAAA4C1),fontSize=11.sp,lineHeight=19.sp)
        Text("طالع صعودی و خانه‌های نجومی هنوز نمایش داده نمی‌شوند؛ برای آن‌ها مختصات جغرافیایی دقیق محل تولد لازم است.",color=Color(0xFFAAA4C1),fontSize=11.sp,lineHeight=19.sp)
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
            "فال تاروت"->tarot[Random.nextInt(tarot.size)]+"\n\nاین کارت برای سرگرمی و تأمل است."
            "سازگاری دو نفر"->"نوع رابطه و تاریخ تولد نفر دوم را وارد کن تا تحلیل نمادین نمایش داده شود."
            "فال حافظ"->"نیت کن، موضوع نیت را انتخاب کن و مهر حافظ را لمس کن تا یک غزل همراه با خلاصه معنایی و تعبیر نمادین دریافت کنی."
            "فال عشق"->"مهربانی زمانی معنا پیدا می‌کند که با احترام و مرزبندی سالم همراه باشد. اگر حرفی ناگفته مانده، گفت‌وگویی آرام پیدا کن."
            "فال شانس"->"عدد نمادین امروز: "+(Math.floorMod(today.dayOfYear,9)+1)+"\nرنگ نمادین: بنفش کهکشانی\nاین موارد صرفاً برای سرگرمی‌اند."
            else->"این بخش در نسخه‌های بعدی کامل‌تر می‌شود."
        }
        when(title) {
            "سازگاری دو نفر" -> CompatibilityContent(birth)
            "چارت تولد" -> BirthChartContent(birth,birthHour,birthMinute,birthCity,birthTimeZone)
            "فال حافظ" -> HafezContent()
            else -> Card(colors=CardDefaults.cardColors(containerColor=Color(0xFF1B1A35)),shape=RoundedCornerShape(22.dp)){Column(Modifier.padding(20.dp)){Text(title,color=Gold,fontSize=22.sp,fontWeight=FontWeight.Bold);Spacer(Modifier.height(14.dp));Text(body,color=Color(0xFFF0EDFA),fontSize=15.sp,lineHeight=28.sp)}}
        }
    }
}


private fun hafezInterpretation(poem:HafezPoem,intention:String):String {
    val s=poem.meaning
    fun hasAny(vararg words:String)=words.any { s.contains(it) }
    val theme=when {
        hasAny("عشق","عاشق","معشوق","یار","وصال","فراق","جدایی","دیدار") ->
            "مضمون این غزل به دلبستگی، انتظار و کیفیت رابطه اشاره دارد."
        hasAny("رنج","دشواری","بلا","صبر","امید","نجات","طوفان","سختی") ->
            "مضمون این غزل از گذر از دشواری‌ها با امید و پایداری می‌گوید."
        hasAny("ریا","سالوس","ظاهر","صداقت","زاهد","تقوا") ->
            "مضمون این غزل بر صداقت، شناخت حقیقت و دوری از ظاهرسازی تأکید دارد."
        hasAny("فرصت","روزگار","عمر","بهار","گل","خزان","زمان") ->
            "مضمون این غزل یادآور گذر زمان و ارزش استفاده آگاهانه از فرصت‌هاست."
        else -> "این غزل دعوتی به تأمل، شناخت خواسته‌های درونی و نگاه دوباره به شرایط است."
    }
    val advice=when(intention) {
        "عشق و رابطه" -> "در رابطه، خواسته‌هایت را روشن و محترمانه بیان کن؛ به رفتار و تعهد دوطرفه بیشتر از حدس و نشانه‌ها تکیه کن."
        "کار و پول" -> "در کار و مسائل مالی، پیش از تصمیم عجولانه اطلاعات را کامل کن و برای پیشرفت، قدمی واقع‌بینانه بردار."
        "تصمیم مهم" -> "برای تصمیم پیش رو، جوانب مختلف و پیامدهای هر انتخاب را بسنج؛ شعر را الهام بگیر، نه حکم قطعی."
        else -> "برای نیتت ببین کدام بخش شعر با شرایط واقعی تو ارتباط دارد؛ تصمیم نهایی را با خرد و آگاهی بگیر."
    }
    return "$theme $advice"
}

@Composable private fun HafezContent() {
    val context=LocalContext.current
    val poems=remember(context) { loadHafezPoems(context) }
    var chosen by remember { mutableStateOf<HafezPoem?>(null) }
    var intention by remember { mutableStateOf("عمومی") }
    var intentionMenu by remember { mutableStateOf(false) }
    val haptic=LocalHapticFeedback.current
    Column(verticalArrangement=Arrangement.spacedBy(14.dp)) {
        Card(colors=CardDefaults.cardColors(containerColor=Color(0xFF242044)),shape=RoundedCornerShape(22.dp)) {
            Column(Modifier.fillMaxWidth().padding(20.dp),horizontalAlignment=Alignment.CenterHorizontally) {
                Text("فال حافظ با نیت تو",color=Gold,fontSize=20.sp,fontWeight=FontWeight.Bold)
                Text("چند لحظه آرام باش و نیت کن. موضوع نیتت را انتخاب کن، سپس انگشتت را روی مهر حافظ بگذار.",color=Color(0xFFD0CBE1),textAlign=TextAlign.Center,fontSize=13.sp,lineHeight=22.sp)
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
                },colors=CardDefaults.cardColors(containerColor=Color(0xFF382B58)),shape=RoundedCornerShape(100.dp)) {
                    Box(Modifier.fillMaxSize(),contentAlignment=Alignment.Center) {
                        Column(horizontalAlignment=Alignment.CenterHorizontally) {
                            Text("☝",fontSize=36.sp)
                            Text("مهر حافظ",color=Gold,fontWeight=FontWeight.Bold,fontSize=18.sp)
                            Text("برای گرفتن فال لمس کن",color=Color.White,fontSize=10.sp)
                        }
                    }
                }
                Text(if(poems.isEmpty()) "مجموعه شعر در دسترس نیست؛ لطفاً برنامه را به‌روزرسانی کن." else "از میان ${poems.size} غزل ذخیره‌شده، یکی به‌صورت تصادفی انتخاب می‌شود.",color=Color(0xFFAAA4C1),fontSize=11.sp)
            }
        }
        chosen?.let { poem ->
            Card(colors=CardDefaults.cardColors(containerColor=Color(0xFF1B1A35)),shape=RoundedCornerShape(20.dp)) {
                Column(Modifier.fillMaxWidth().padding(18.dp),verticalArrangement=Arrangement.spacedBy(12.dp)) {
                    Text(poem.title,color=Gold,fontWeight=FontWeight.Bold,fontSize=18.sp)
                    Text(poem.verses,color=Color(0xFFF0EDFA),fontSize=14.sp,lineHeight=29.sp)
                    Divider(color=Color(0xFF51466F))
                    Text("خلاصهٔ معنایی منبع (برخی با هوش مصنوعی)",color=Gold,fontWeight=FontWeight.Bold)
                    Text(if(poem.meaning.isBlank()) "برای این غزل هنوز خلاصهٔ معنایی ثبت نشده است." else poem.meaning,color=Color(0xFFE0DCEE),fontSize=13.sp,lineHeight=24.sp)
                    Text("تعبیر فال",color=Gold,fontWeight=FontWeight.Bold)
                    Text(hafezInterpretation(poem,intention),color=Color(0xFFE0DCEE),fontSize=13.sp,lineHeight=24.sp)
                    Text("منبع متن: گنجور · ${poem.source}",color=Color(0xFFAAA4C1),fontSize=10.sp)
                    TextButton(onClick={chosen=null}) { Text("گرفتن فال تازه",color=Gold) }
                }
            }
        }
    }
}

@Composable private fun Tile(title:String,sub:String,modifier:Modifier=Modifier,onClick:()->Unit) {
    Card(modifier.clickable{onClick()},colors=CardDefaults.cardColors(containerColor=Panel),shape=RoundedCornerShape(18.dp)){Column(Modifier.padding(14.dp)){Text(title,color=Gold,fontWeight=FontWeight.Bold);Spacer(Modifier.height(4.dp));Text(sub,color=Color(0xFFBDB7D4),fontSize=11.sp)}}
}
@Composable private fun FeatureTile(f:Feature,modifier:Modifier=Modifier,onClick:()->Unit) {
    Card(modifier.clickable{onClick()},colors=CardDefaults.cardColors(containerColor=Panel),shape=RoundedCornerShape(18.dp)){Row(Modifier.padding(13.dp),verticalAlignment=Alignment.CenterVertically){Text(f.emoji,fontSize=27.sp);Spacer(Modifier.width(10.dp));Column{Text(f.title,fontWeight=FontWeight.SemiBold,fontSize=13.sp);Text(f.sub,color=Color(0xFF9E98B8),fontSize=10.sp)}}}
}
