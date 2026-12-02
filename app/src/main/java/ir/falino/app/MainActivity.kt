package ir.falino.app

import android.os.Bundle
import androidx.activity.ComponentActivity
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
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import java.time.LocalDate
import kotlin.random.Random

private val Gold = Color(0xFFE7C477)
private val Night = Color(0xFF090B1A)
private val Panel = Color(0xFF171A30)

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent { FalinoTheme { FalinoApp() } }
    }
}

@Composable private fun FalinoTheme(content: @Composable () -> Unit) {
    MaterialTheme(colorScheme = darkColorScheme(primary=Gold,secondary=Color(0xFF8C72D8),background=Night,surface=Panel,onBackground=Color.White,onSurface=Color.White),content=content)
}

private data class Zodiac(val name:String,val symbol:String,val element:String,val traits:String)
private val zodiac=listOf(
    Zodiac("حمل","♈","آتش","پرانرژی، پیش‌قدم و شجاع"), Zodiac("ثور","♉","خاک","صبور، وفادار و واقع‌گرا"),
    Zodiac("جوزا","♊","هوا","کنجکاو، اجتماعی و خوش‌فکر"), Zodiac("سرطان","♋","آب","احساسی، حمایتگر و خانواده‌دوست"),
    Zodiac("اسد","♌","آتش","خلاق، گرم و بااعتمادبه‌نفس"), Zodiac("سنبله","♍","خاک","دقیق، تحلیل‌گر و منظم"),
    Zodiac("میزان","♎","هوا","متعادل، دیپلمات و زیبایی‌دوست"), Zodiac("عقرب","♏","آب","عمیق، رازدار و پرتلاش"),
    Zodiac("قوس","♐","آتش","ماجراجو، خوش‌بین و مستقل"), Zodiac("جدی","♑","خاک","هدفمند، واقع‌بین و بلندپرواز"),
    Zodiac("دلو","♒","هوا","نوآور، انسان‌دوست و متفاوت"), Zodiac("حوت","♓","آب","هنرمند، همدل و خیال‌پرداز")
)
private val animals=listOf("موش 🐀","گاو 🐂","ببر 🐅","خرگوش 🐇","اژدها 🐉","مار 🐍","اسب 🐎","بز 🐐","میمون 🐒","خروس 🐓","سگ 🐕","خوک 🐖")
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
private fun animalFor(year:Int)=animals[Math.floorMod(year-4,12)]
private fun moonAge(date:LocalDate):Double {
    val days=date.toEpochDay()-LocalDate.of(2000,1,6).toEpochDay()
    return ((days%29.530588853)+29.530588853)%29.530588853
}
private fun moonFor(date:LocalDate):String {
    val p=moonAge(date)/29.530588853
    return when {p<.04||p>.96->"ماه نو 🌑";p<.23->"هلال افزاینده 🌒";p<.29->"تربیع اول 🌓";p<.48->"کوژ افزاینده 🌔";p<.54->"ماه کامل 🌕";p<.73->"کوژ کاهنده 🌖";p<.79->"تربیع آخر 🌗";else->"هلال کاهنده 🌘"}
}
private val messages=listOf("امروز فرصتی برای دیدن یک مسیر تازه داری؛ پیش از تصمیم، جزئیات را بررسی کن.","یک گفت‌وگوی صادقانه می‌تواند سوءتفاهمی قدیمی را کم‌رنگ کند.","به جای عجله، یک قدم کوچک اما پیوسته بردار؛ استمرار امروز ارزشمند است.","در کارهایت انعطاف داشته باش؛ شاید بهترین راه‌حل از جایی غیرمنتظره برسد.","برای خودت زمانی کنار بگذار و انرژی‌ات را متعادل کن.")
private data class Feature(val title:String,val sub:String,val emoji:String)
private val features=listOf(
    Feature("فال روزانه","پیام امروز ستاره‌ها","☀️"),Feature("فال ماهانه","نگاهی به ماه پیش رو","🌙"),Feature("فال سالانه","چشم‌انداز سال","✨"),
    Feature("ماه و تقویم قمری","فاز و روشنایی ماه","🌘"),Feature("حیوان سال","طالع‌بینی دوازده‌گانه","🐉"),Feature("چارت تولد","نقشه نمادین آسمان","🪐"),
    Feature("سازگاری دو نفر","هماهنگی ماه‌های تولد","💞"),Feature("فال تاروت","یک کارت برای تأمل","🃏"),Feature("فال حافظ","یک نیت و یک پیام","📜"),
    Feature("فال عشق","نگاهی به رابطه","💗"),Feature("فال شانس","عدد و رنگ نمادین","🍀"),Feature("پروفایل تولد","اطلاعات شخصی تو","👤")
)
private val tarot=listOf("احمق 🃏 — آغاز یک مسیر تازه؛ با ذهنی باز قدم اول را بردار.","جادوگر ✨ — توانایی تبدیل ایده به عمل؛ از مهارت‌هایت استفاده کن.","کاهنه اعظم 🌙 — درون‌نگری؛ پیش از پاسخ خوب گوش بده.","عاشقان 💞 — انتخابی هماهنگ با ارزش‌های قلبی‌ات.","ارابه 🏇 — اراده و حرکت؛ تمرکزت را حفظ کن.","قدرت 🦁 — شجاعت همراه با مهربانی.","ستاره ⭐ — امید و بازسازی؛ بهبود را با قدمی کوچک آغاز کن.","خورشید ☀️ — شفافیت و شادی؛ موفقیت‌های کوچک را ببین.")

@Composable private fun FalinoApp() {
    var page by remember { mutableStateOf("خانه") }
    var selected by remember { mutableStateOf<String?>(null) }
    var birth by remember { mutableStateOf(LocalDate.of(2000,1,1)) }
    val sign=signFor(birth); val today=LocalDate.now()
    Column(Modifier.fillMaxSize().background(Brush.verticalGradient(listOf(Color(0xFF17132E),Night,Color(0xFF080A17))))) {
        Row(Modifier.fillMaxWidth().padding(20.dp),verticalAlignment=Alignment.CenterVertically) {
            Column(Modifier.weight(1f)){Text("فالینو",color=Gold,fontSize=28.sp,fontWeight=FontWeight.Bold);Text("جهانی از نشانه‌ها، برای شناخت بهتر خودت",color=Color(0xFFB8B2D0),fontSize=11.sp)}
            Text("✦",color=Gold,fontSize=32.sp)
        }
        Box(Modifier.weight(1f).fillMaxWidth()) {
            if(selected!=null) Detail(selected!!,sign,birth,today){selected=null}
            else when(page) {"خانه"->Home(sign,birth,today){selected=it};"کشف فال‌ها"->Explore{selected=it};else->Profile(birth,{birth=it},sign)}
        }
        if(selected==null) NavigationBar(containerColor=Color(0xFF101226),contentColor=Gold) {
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
                Spacer(Modifier.height(12.dp));Text(sign.symbol+" نشان تولد: "+sign.name+"     "+animalFor(birth.year),color=Color(0xFFC9C2E8),fontSize=12.sp)
                TextButton(onClick={open("فال روزانه")}){Text("مشاهده جزئیات ←",color=Gold)}
            }
        }
        Spacer(Modifier.height(14.dp))
        Row(horizontalArrangement=Arrangement.spacedBy(10.dp)){Tile(moonFor(today),"فاز تقریبی ماه",Modifier.weight(1f)){open("ماه و تقویم قمری")};Tile(sign.symbol+" "+sign.name,sign.element,Modifier.weight(1f)){open("چارت تولد")}}
        Spacer(Modifier.height(20.dp));Text("سفر خودشناسی را شروع کن",fontWeight=FontWeight.Bold,fontSize=17.sp);Spacer(Modifier.height(10.dp))
        features.take(8).chunked(2).forEach { row ->
            Row(horizontalArrangement=Arrangement.spacedBy(10.dp)){row.forEach{f->FeatureTile(f,Modifier.weight(1f)){open(f.title)}};if(row.size==1)Spacer(Modifier.weight(1f))}
            Spacer(Modifier.height(9.dp))
        }
        Text("فالینو برای سرگرمی و خوداندیشی طراحی شده است؛ فال‌ها پیش‌بینی قطعی آینده نیستند.",color=Color(0xFF89849F),fontSize=10.sp);Spacer(Modifier.height(16.dp))
    }
}
@Composable private fun Explore(open:(String)->Unit) {
    LazyColumn(Modifier.fillMaxSize().padding(horizontal=16.dp),verticalArrangement=Arrangement.spacedBy(9.dp)) {
        item{Text("همه ابزارهای فالینو",fontSize=21.sp,fontWeight=FontWeight.Bold);Text("بخشی را انتخاب کن",color=Color.LightGray)}
        items(features){f->FeatureTile(f,Modifier.fillMaxWidth()){open(f.title)}}
    }
}
@Composable private fun Profile(date:LocalDate,change:(LocalDate)->Unit,sign:Zodiac) {
    Column(Modifier.fillMaxSize().padding(18.dp),horizontalAlignment=Alignment.CenterHorizontally) {
        Text("پروفایل تولد",fontSize=22.sp,fontWeight=FontWeight.Bold);Text("تاریخ نمونه؛ با دکمه‌ها تغییرش بده",color=Color.LightGray)
        Spacer(Modifier.height(20.dp));Text("%04d/%02d/%02d".format(date.year,date.monthValue,date.dayOfMonth),color=Gold,fontSize=26.sp)
        Row(horizontalArrangement=Arrangement.spacedBy(8.dp)){OutlinedButton(onClick={change(date.minusDays(1))}){Text("روز قبل")};OutlinedButton(onClick={change(date.plusDays(1))}){Text("روز بعد")}}
        Spacer(Modifier.height(20.dp));Tile(sign.symbol+" "+sign.name,"عنصر "+sign.element,Modifier.fillMaxWidth()){};Spacer(Modifier.height(10.dp))
        Tile(animalFor(date.year),"حیوان سال تخمینی",Modifier.fillMaxWidth()){}
        Text("برای تولدهای ژانویه و فوریه باید تاریخ سال نوی چینی بررسی شود.",color=Color.LightGray,textAlign=TextAlign.Center,modifier=Modifier.padding(18.dp))
    }
}
@Composable private fun Detail(title:String,sign:Zodiac,birth:LocalDate,today:LocalDate,back:()->Unit) {
    Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(18.dp)) {
        TextButton(onClick=back){Text("→ بازگشت",color=Gold)}
        val body=when(title) {
            "فال روزانه"->messages[Math.floorMod(today.toEpochDay().toInt()+zodiac.indexOf(sign)*13,messages.size)]+"\n\nدر کار و تصمیم‌ها کیفیت را به سرعت ترجیح بده. در روابط، شنیدن فعال می‌تواند نتیجه بهتری از پاسخ فوری داشته باشد."
            "فال ماهانه"->"این ماه را به سه بخش تقسیم کن: در آغاز اولویت‌ها را روشن کن؛ در میانه از فرصت همکاری استفاده کن؛ و در پایان نتیجه‌ها را مرور کن."
            "فال سالانه"->"سال پیش رو را فرصتی برای ساختن عادت‌های پایدار ببین. در کار، یادگیری یک مهارت تازه و در روابط، گفت‌وگوی شفاف می‌تواند کمک‌کننده باشد."
            "ماه و تقویم قمری"->moonFor(today)+"\nسن تقریبی ماه: "+String.format("%.1f",moonAge(today))+" روز\nاین محاسبه تقریبی است و زمان طلوع و غروب را شامل نمی‌شود."
            "حیوان سال"->animalFor(birth.year)+"\nمرز دقیق هر سال چینی با سال نوی قمری تعیین می‌شود؛ این نسخه بر اساس سال میلادی تخمین می‌زند."
            "چارت تولد"->sign.symbol+" نشان خورشیدی: "+sign.name+"\nعنصر: "+sign.element+"\nویژگی نمادین: "+sign.traits+"\n\nبرای محاسبه ماه، طالع، خانه‌ها و موقعیت دقیق سیارات به ساعت و شهر تولد و موتور اپمریس معتبر نیاز است."
            "فال تاروت"->tarot[Random.nextInt(tarot.size)]+"\n\nاین کارت برای سرگرمی و تأمل است."
            "سازگاری دو نفر"->"هماهنگی نمادین "+(if(sign.element=="آتش"||sign.element=="هوا")"۸۲" else "۷۶")+"٪\nگفت‌وگو، احترام و شناخت متقابل بسیار مهم‌تر از نشان‌های تولد هستند."
            "فال حافظ"->"نیت کن و چند لحظه به پرسشت فکر کن.\n\nپیام نمادین: گاهی پاسخ در شکیبایی و دیدن نشانه‌های ساده زندگی پنهان است."
            "فال عشق"->"مهربانی زمانی معنا پیدا می‌کند که با احترام و مرزبندی سالم همراه باشد. اگر حرفی ناگفته مانده، گفت‌وگویی آرام پیدا کن."
            "فال شانس"->"عدد نمادین امروز: "+(Math.floorMod(today.dayOfYear,9)+1)+"\nرنگ نمادین: بنفش کهکشانی\nاین موارد صرفاً برای سرگرمی‌اند."
            else->"این بخش در نسخه‌های بعدی کامل‌تر می‌شود."
        }
        Card(colors=CardDefaults.cardColors(containerColor=Color(0xFF1B1A35)),shape=RoundedCornerShape(22.dp)){Column(Modifier.padding(20.dp)){Text(title,color=Gold,fontSize=22.sp,fontWeight=FontWeight.Bold);Spacer(Modifier.height(14.dp));Text(body,color=Color(0xFFF0EDFA),fontSize=15.sp,lineHeight=28.sp)}}
    }
}
@Composable private fun Tile(title:String,sub:String,modifier:Modifier=Modifier,onClick:()->Unit) {
    Card(modifier.clickable{onClick()},colors=CardDefaults.cardColors(containerColor=Panel),shape=RoundedCornerShape(18.dp)){Column(Modifier.padding(14.dp)){Text(title,color=Gold,fontWeight=FontWeight.Bold);Spacer(Modifier.height(4.dp));Text(sub,color=Color(0xFFBDB7D4),fontSize=11.sp)}}
}
@Composable private fun FeatureTile(f:Feature,modifier:Modifier=Modifier,onClick:()->Unit) {
    Card(modifier.clickable{onClick()},colors=CardDefaults.cardColors(containerColor=Panel),shape=RoundedCornerShape(18.dp)){Row(Modifier.padding(13.dp),verticalAlignment=Alignment.CenterVertically){Text(f.emoji,fontSize=27.sp);Spacer(Modifier.width(10.dp));Column{Text(f.title,fontWeight=FontWeight.SemiBold,fontSize=13.sp);Text(f.sub,color=Color(0xFF9E98B8),fontSize=10.sp)}}}
}
