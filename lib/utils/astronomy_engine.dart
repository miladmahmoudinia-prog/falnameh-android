import 'dart:math';
import 'jalali_date.dart';

class MoonPhaseInfo {
  final double ageDays; // 0 .. 29.53
  final int illuminationPercent; // 0 .. 100
  final double phaseFraction; // 0.0 .. 1.0
  final String phaseName;
  final String emoji;
  final String spiritualMeaning;
  final String practicalAdvice;

  const MoonPhaseInfo({
    required this.ageDays,
    required this.illuminationPercent,
    required this.phaseFraction,
    required this.phaseName,
    required this.emoji,
    required this.spiritualMeaning,
    required this.practicalAdvice,
  });
}

class LunarZodiacStatus {
  final int signIndex; // 0..11 (حمل تا حوت)
  final String signName;
  final String signSymbol;
  final double degreeInSign;
  final bool isQamarDarAqrab;
  final bool isNearAqrabTransition;
  final String statusTitle;
  final String guidance;
  final String recommendedActs;
  final String cautionActs;

  const LunarZodiacStatus({
    required this.signIndex,
    required this.signName,
    required this.signSymbol,
    required this.degreeInSign,
    required this.isQamarDarAqrab,
    required this.isNearAqrabTransition,
    required this.statusTitle,
    required this.guidance,
    required this.recommendedActs,
    required this.cautionActs,
  });
}

class PlanetaryHour {
  final int hourOfDay; // 0..23
  final String timeRangeLabel;
  final String planetPersian;
  final String planetTitle;
  final String symbol;
  final String fortuneLevel; // 'سعد اکبر' | 'سعد اصغر' | 'سعد باعزت' | 'ممتزج' | 'سعد سریع' | 'احتیاط' | 'سنگین'
  final int qualityTier; // 2 = بسیار سعد, 1 = خوب/ممتزج, 0 = احتیاط
  final String bestFor;
  final bool isCurrentHour;

  const PlanetaryHour({
    required this.hourOfDay,
    required this.timeRangeLabel,
    required this.planetPersian,
    required this.planetTitle,
    required this.symbol,
    required this.fortuneLevel,
    required this.qualityTier,
    required this.bestFor,
    required this.isCurrentHour,
  });
}

class BiorhythmStatus {
  final int daysAlive;
  final int physical; // -100 .. +100 (normalized to 0..100 for UI vitality)
  final int emotional;
  final int intellectual;
  final int intuitive;
  final int overallHarmony;
  final String summary;

  const BiorhythmStatus({
    required this.daysAlive,
    required this.physical,
    required this.emotional,
    required this.intellectual,
    required this.intuitive,
    required this.overallHarmony,
    required this.summary,
  });
}

class AstronomyEngine {
  static const List<String> burjNames = [
    'حَمَل (فروردین)',
    'ثور (اردیبهشت)',
    'جوزا (خرداد)',
    'سرطان (تیر)',
    'اسد (مرداد)',
    'سنبله (شهریور)',
    'میزان (مهر)',
    'عقرب (آبان)',
    'قوس (آذر)',
    'جدی (دی)',
    'دلو (بهمن)',
    'حوت (اسفند)',
  ];

  static const List<String> burjSymbols = [
    '♈', '♉', '♊', '♋', '♌', '♍', '♎', '♏', '♐', '♑', '♒', '♓'
  ];

  /// تبدیل تاریخ و زمان به عدد روز ژولین (Julian Day)
  static double toJulianDay(DateTime utc) {
    int y = utc.year;
    int m = utc.month;
    final double d = utc.day +
        (utc.hour + utc.minute / 60.0 + utc.second / 3600.0) / 24.0;
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final int a = y ~/ 100;
    final int b = 2 - a + (a ~/ 4);
    return (365.25 * (y + 4716)).floorToDouble() +
        (30.6001 * (m + 1)).floorToDouble() +
        d +
        b -
        1524.5;
  }

  /// محاسبه دقیق فاز زنده ماه در آسمان
  static MoonPhaseInfo getMoonPhase([DateTime? now]) {
    final dt = (now ?? DateTime.now()).toUtc();
    final jd = toJulianDay(dt);
    // ماه نو مرجع نجومی: 2000-01-06 18:14 UTC => JD 2451550.26
    const double synodicMonth = 29.530588853;
    double cycles = (jd - 2451550.26) / synodicMonth;
    double frac = cycles - cycles.floorToDouble();
    if (frac < 0) frac += 1.0;

    final double age = frac * synodicMonth;
    final double illum = ((1.0 - cos(2.0 * pi * frac)) / 2.0) * 100.0;
    final int illumPct = illum.round().clamp(0, 100);

    String name;
    String emoji;
    String meaning;
    String advice;

    if (age < 1.85) {
      name = 'ماه نو (محاق و ولادت هلال)';
      emoji = '🌑';
      meaning = 'لحظه کاشتن بذر نیت‌های تازه در سکوت کیهانی و پالایش ذهن از گذشته.';
      advice = 'اهداف ماه پیش‌رو را بنویسید، نیت کنید و از شتاب در تصمیم‌های پرریسک بپرهیزید.';
    } else if (age < 5.53) {
      name = 'هلال فزاینده (آغاز روشنایی)';
      emoji = '🌒';
      meaning = 'جوانه زدن امید، حرکت رو به رشد انرژی حیاتی و گشوده شدن درهای تازه.';
      advice = 'بهترین زمان برای برداشتن گام اول در پروژه‌ها، یادگیری مهارت نو و ارسال پیام‌های مهم.';
    } else if (age < 9.22) {
      name = 'تربیع اول (نیمه‌ماه فزاینده)';
      emoji = '🌓';
      meaning = 'فاز اراده، تصمیم‌گیری قاطع و عبور پرقدرت از موانع اولیه مسیر.';
      advice = 'کارهای نیمه‌تمام را با جدیت پیگیری کنید؛ شجاعت و اقدام عملی امروز نتیجه دوچندان دارد.';
    } else if (age < 12.91) {
      name = 'ماه کوهان‌دار فزاینده';
      emoji = '🌔';
      meaning = 'اوج‌گیری برکت، تکمیل جزئیات و نزدیک شدن تلاش‌ها به نقطه ثمر.';
      advice = 'زمان مذاکره، توسعه کسب‌وکار، تقویت روابط عاطفی و صیقل دادن برنامه‌هاست.';
    } else if (age < 16.61) {
      name = 'بدر کامل (ماه شب چهارده)';
      emoji = '🌕';
      meaning = 'درخشش کامل شهود، آشکار شدن حقایق پنهان و اوج احساسات و انرژی کیهانی.';
      advice = 'احساسات را با آرامش مدیریت کنید، شکرگزاری نمایید و از مشاجره‌های هیجانی پرهیز کنید.';
    } else if (age < 20.30) {
      name = 'ماه کوهان‌دار کاهنده';
      emoji = '🌖';
      meaning = 'فصل برداشت خردمندانه، انتقال تجربه و قدردانی از نعمت‌های موجود.';
      advice = 'زمان عالی برای جمع‌بندی کارها، مشاوره دادن، صله رحم و بازنگری مالی.';
    } else if (age < 23.99) {
      name = 'تربیع آخر (نیمه‌ماه کاهنده)';
      emoji = '🌗';
      meaning = 'رهایی از بارهای ذهنی اضافی، بخشش کدورت‌ها و سبک‌سازی روح.';
      advice = 'عادت‌های فرساینده را کنار بگذارید، بدهی‌ها یا تعهدات معوق را تسویه و محیطتان را مرتب کنید.';
    } else if (age < 27.68) {
      name = 'هلال پایانی (خلوت حکیمانه)';
      emoji = '🌘';
      meaning = 'آرامش عمیق درونی، شهود عرفانی، استراحت و بازیابی قوای روحی و جسمی.';
      advice = 'به خواب باکیفیت، نیایش، مطالعه آرام و تجدید قوا پیش از ماه نو بعدی بپردازید.';
    } else {
      name = 'در آستانه ماه نو';
      emoji = '🌑';
      meaning = 'پایان یک چرخه کامل قمری و آماده‌سازی درون برای تولدی تازه.';
      advice = 'از آغاز معاملات پرشتاب خودداری کرده و بر آرامش درون تمرکز کنید.';
    }

    return MoonPhaseInfo(
      ageDays: age,
      illuminationPercent: illumPct,
      phaseFraction: frac,
      phaseName: name,
      emoji: emoji,
      spiritualMeaning: meaning,
      practicalAdvice: advice,
    );
  }

  /// محاسبه طول دایرةالبروجی ماه و بررسی دقیق قمر در عقرب
  static LunarZodiacStatus getLunarZodiacStatus([DateTime? now]) {
    final dt = (now ?? DateTime.now()).toUtc();
    final jd = toJulianDay(dt);
    final double d = jd - 2451545.0; // روزها از J2000.0

    // فرمول نجومی طول میانگین و آنومالی ماه (دقت ~۱ درجه برای تعیین برج)
    double l = (218.316 + 13.176396 * d) % 360.0;
    if (l < 0) l += 360.0;
    double mMoon = (134.963 + 13.064993 * d) % 360.0;
    if (mMoon < 0) mMoon += 360.0;
    final double mRad = mMoon * pi / 180.0;

    // معادله مرکز ماه (Equation of the Center)
    double lambda = (l + 6.289 * sin(mRad)) % 360.0;
    if (lambda < 0) lambda += 360.0;

    final int signIdx = (lambda ~/ 30.0).clamp(0, 11);
    final double degInSign = lambda - (signIdx * 30.0);

    // در تقویم نجومی سنتی ایران:
    // ۱. عبور ماه از برج عقرب (۲۱۰ تا ۲۴۰ درجه) = قمر در برج عقرب
    // ۲. عبور از اواخر عقرب و اوایل قوس (تا حدود ۲۴۶ درجه) = صورت فلکی عقرب
    final bool inScorpioSign = signIdx == 7;
    final bool inScorpioConstellationTail = (lambda >= 240.0 && lambda <= 245.5);
    final bool isQamar = inScorpioSign;

    if (isQamar) {
      return LunarZodiacStatus(
        signIndex: signIdx,
        signName: burjNames[signIdx],
        signSymbol: burjSymbols[signIdx],
        degreeInSign: degInSign,
        isQamarDarAqrab: true,
        isNearAqrabTransition: false,
        statusTitle: 'احتیاط نجومی: قمر در برج عقرب قرار دارد',
        guidance:
            'هم‌اکنون ماه در محدوده برج عقرب در حال گذر است. در سنت نجومی ایران توصیه شده در این حدود دو و نیم روز، از شتاب در عقد و نکاح یا آغاز تعهدات سنگین پرهیز شود و کارها با صدقه، آرامش و توکل انجام گیرد.',
        recommendedActs: 'ادامه کارهای روزمره، مطالعه، پژوهش، نیایش، صدقه صبحگاهی و برنامه‌ریزی.',
        cautionActs: 'امضای عقدنامه ازدواج، آغاز شراکت کلان جدید، جراحی غیراضطراری و مشاجره.',
      );
    } else if (inScorpioConstellationTail) {
      return LunarZodiacStatus(
        signIndex: signIdx,
        signName: burjNames[signIdx],
        signSymbol: burjSymbols[signIdx],
        degreeInSign: degInSign,
        isQamarDarAqrab: false,
        isNearAqrabTransition: true,
        statusTitle: 'گذر از مرز صورت فلکی عقرب به قوس (احتیاط ملایم)',
        guidance:
            'ماه از برج عقرب خارج شده و وارد برج قوس گشته اما هنوز به مرز صورت فلکی عقرب نزدیک است. برای امور بسیار حساس مانند عقد دائم، چند ساعت صبر کردن احتیاط مستحب است.',
        recommendedActs: 'سفر، آموزش، پیگیری کارهای جاری، ورزش و گفت‌وگوهای دوستانه.',
        cautionActs: 'تصمیم‌های عجولانه مالی بدون مشورت.',
      );
    } else {
      return LunarZodiacStatus(
        signIndex: signIdx,
        signName: burjNames[signIdx],
        signSymbol: burjSymbols[signIdx],
        degreeInSign: degInSign,
        isQamarDarAqrab: false,
        isNearAqrabTransition: false,
        statusTitle: 'آسمان سعد و بلامانع (خارج از قمر در عقرب)',
        guidance:
            'ماه هم‌اکنون در برج «${burjNames[signIdx]}» می‌درخشد و هیچ‌گونه نحوست قمر در عقرب در آسمان امروز وجود ندارد. با دلی آرام و توکل بر خدا به انجام امور مهم، قراردادها و پیوندهای مبارک بپردازید.',
        recommendedActs: 'عقد و خواستگاری، امضای قرارداد، خرید و فروش، سفر، آغاز کار نو و دیدارهای مهم.',
        cautionActs: 'تنها رعایت ساعات سعد کوکبی روز برای هم‌افزایی بیشتر پیشنهاد می‌شود.',
      );
    }
  }

  /// ترتیب کلدانی کواکب سبعه (از کندترین مدار تا سریع‌ترین مدار)
  /// ۰: زحل، ۱: مشتری، ۲: مریخ، ۳: شمس، ۴: زهره، ۵: عطارد، ۶: قمر
  static const List<Map<String, dynamic>> _chaldeanPlanets = [
    {
      'fa': 'کیوان (زحل)',
      'title': 'کوکب استقامت و ساختار',
      'sym': '🪐',
      'level': 'سنگین (نیازمند تأمل)',
      'tier': 0,
      'best': 'مناسب کارهای زیربنایی، ملک و ساختمان، برنامه‌ریزی بلندمدت و تمرکز عمیق؛ پرهیز از عجله.',
    },
    {
      'fa': 'هرمز (مشتری)',
      'title': 'سعد اکبر کیهانی',
      'sym': '♃',
      'level': 'سعد اکبر (بسیار مبارک)',
      'tier': 2,
      'best': 'بهترین ساعت برای عقد، قرارداد مالی، افتتاح کسب‌وکار، خرید کلان، تقاضای ترفیع و دعا.',
    },
    {
      'fa': 'بهرام (مریخ)',
      'title': 'کوکب اراده و حرکت',
      'sym': '♂️',
      'level': 'نیازمند احتیاط (پرشور)',
      'tier': 0,
      'best': 'مناسب ورزش، کارهای فنی و فیزیکی و غلبه بر تنبلی؛ پرهیز از بحث تند و آغاز شراکت حساس.',
    },
    {
      'fa': 'خورشید (شمس)',
      'title': 'سعد تابناک و باعزت',
      'sym': '☀️',
      'level': 'سعد و عزت‌بخش',
      'tier': 2,
      'best': 'عالی برای دیدار با مدیران، امور اداری، مدیریت، سخنرانی، برندینگ و تصمیم‌های کلیدی.',
    },
    {
      'fa': 'ناهید (زهره)',
      'title': 'سعد اصغر و مهرآفرین',
      'sym': '♀️',
      'level': 'سعد اصغر (بسیار دلنشین)',
      'tier': 2,
      'best': 'فوق‌العاده برای خواستگاری، آشتی، ابراز محبت، خرید لباس و جواهر، هنر، مهمانی و زیبایی.',
    },
    {
      'fa': 'تیر (عطارد)',
      'title': 'کوکب خرد و ارتباطات',
      'sym': '☿',
      'level': 'ممتزج و هوشمند',
      'tier': 1,
      'best': 'عالی برای مطالعه، آزمون، برنامه‌نویسی، نویسندگی، حسابرسی، مذاکره تجاری و ارسال پیام.',
    },
    {
      'fa': 'ماه (قمر)',
      'title': 'کوکب شهود و پویایی',
      'sym': '🌙',
      'level': 'سعد روان و سریع',
      'tier': 1,
      'best': 'مناسب برای سفر، جابه‌جایی، خریدهای روزمره، پیگیری نامه‌ها، امور خانوادگی و صله رحم.',
    },
  ];

  /// محاسبه ۲۴ ساعت کوکبی امروز بر اساس روز هفته
  static List<PlanetaryHour> getTodayPlanetaryHours([DateTime? now]) {
    final dt = now ?? DateTime.now();
    // سیاره حاکم بر ساعت اول روز (طلوع آفتاب ~ ساعت ۶ صبح):
    // شنبه(6)->زحل(0), یکشنبه(7)->شمس(3), دوشنبه(1)->قمر(6), سه‌شنبه(2)->مریخ(2), چهارشنبه(3)->عطارد(5), پنجشنبه(4)->مشتری(1), جمعه(5)->زهره(4)
    final Map<int, int> dayRulerIndex = {
      DateTime.saturday: 0,
      DateTime.sunday: 3,
      DateTime.monday: 6,
      DateTime.tuesday: 2,
      DateTime.wednesday: 5,
      DateTime.thursday: 1,
      DateTime.friday: 4,
    };

    final int startPlanet = dayRulerIndex[dt.weekday] ?? 3;
    final List<PlanetaryHour> hours = [];

    // از ساعت ۶ بامداد تا ۵ بامداد فردا (۲۴ ساعت کامل به ترتیب سنتی ساعات نجومی)
    for (int i = 0; i < 24; i++) {
      final int clockHour = (6 + i) % 24;
      final int nextHour = (clockHour + 1) % 24;
      final pIdx = (startPlanet + i) % 7;
      final p = _chaldeanPlanets[pIdx];

      final h1 = clockHour.toString().padLeft(2, '0');
      final h2 = nextHour.toString().padLeft(2, '0');
      final label = JalaliDate.toPersianDigits('$h1:00 تا $h2:00');

      hours.add(
        PlanetaryHour(
          hourOfDay: clockHour,
          timeRangeLabel: label,
          planetPersian: p['fa'] as String,
          planetTitle: p['title'] as String,
          symbol: p['sym'] as String,
          fortuneLevel: p['level'] as String,
          qualityTier: p['tier'] as int,
          bestFor: p['best'] as String,
          isCurrentHour: dt.hour == clockHour,
        ),
      );
    }
    return hours;
  }

  /// محاسبه بیوریتم ۴ گانه دقیق از روی تاریخ تولد شمسی تا امروز
  static BiorhythmStatus calculateBiorhythm(JalaliDate birthDate, [DateTime? now]) {
    final target = now ?? DateTime.now();
    final todayClean = DateTime(target.year, target.month, target.day);
    final birthDt = birthDate.toDateTime();
    final int days = max(1, todayClean.difference(birthDt).inDays);

    int wave(double period) {
      final double s = sin(2.0 * pi * days / period);
      // تبدیل بازه [-1, +1] به درصد انرژی زیستی [15 .. 99]
      return (57.0 + 42.0 * s).round().clamp(15, 99);
    }

    final phys = wave(23.0);
    final emot = wave(28.0);
    final intel = wave(33.0);
    final intu = wave(38.0);
    final avg = ((phys + emot + intel + intu) / 4.0).round();

    String summary;
    if (avg >= 75) {
      summary = 'امروز در اوج هم‌افزایی چرخه‌های زیستی خود هستید! توان جسمی، وضوح فکری و شهود قلبی‌تان در بالاترین سطح هماهنگی می‌درخشند.';
    } else if (intel >= 75) {
      summary = 'امروز چرخه ذهنی و تحلیلی شما بسیار نیرومند است؛ زمانی طلایی برای تصمیم‌های کاری، مطالعه، برنامه‌ریزی و مذاکره.';
    } else if (emot >= 75) {
      summary = 'چرخه عاطفی و خلاقیت شما در اوج لطافت قرار دارد؛ روزی فوق‌العاده برای عشق‌ورزی، هنر، دیدار عزیزان و همدلی.';
    } else if (intu >= 75) {
      summary = 'ندای شهود و حس ششم شما امروز بسیار بیدار است؛ به الهام‌های ناگهانی و گواهی دل خود اعتماد کنید.';
    } else {
      summary = 'امروز روز تجدید قوا و تعادل آرام است؛ با ریتم ملایم حرکت کنید، به جسمتان استراحت کافی بدهید و از فشار کاری مضاعف بپرهیزید.';
    }

    return BiorhythmStatus(
      daysAlive: days,
      physical: phys,
      emotional: emot,
      intellectual: intel,
      intuitive: intu,
      overallHarmony: avg,
      summary: summary,
    );
  }

  /// عنصر چرخه ۶۰ ساله سال تولد (چوب، آتش، خاک، فلز، آب)
  static String getSixtyYearStemElement(int jalaliYear) {
    final gy = jalaliYear + 621;
    final lastDigit = gy % 10;
    // 0,1: فلز | 2,3: آب | 4,5: چوب | 6,7: آتش | 8,9: خاک
    switch (lastDigit) {
      case 0:
      case 1:
        return 'فلز (استوار و برنده)';
      case 2:
      case 3:
        return 'آب (شهودی و روان)';
      case 4:
      case 5:
        return 'چوب (زاینده و خلاق)';
      case 6:
      case 7:
        return 'آتش (پیشرو و تابناک)';
      default:
        return 'خاک (ریشه‌دار و پایدار)';
    }
  }

  /// درجه دقیق خورشید در برج تولد شمسی (۰ تا ۳۰ درجه)
  static int getSolarDegreeInSign(JalaliDate birthDate) {
    if (birthDate.month <= 6) {
      return ((birthDate.day - 1) * 30 / 31).round().clamp(0, 29) + 1;
    }
    return birthDate.day.clamp(1, 30);
  }

  /// کیفیت سه‌گانه نجومی برج (کاردینال، ثابت، متغیر)
  static String getModality(int jalaliMonth) {
    final r = (jalaliMonth - 1) % 3;
    if (r == 0) {
      return 'آغازگر (کاردینال) — پیشگام، تحول‌آفرین و رهبر ذاتی در شروع فصل';
    } else if (r == 1) {
      return 'استوار (ثابت) — پایدار، متمرکز، وفادار و سازنده دستاوردهای ماندگار';
    } else {
      return 'منعطف (متغیر) — خردمند، سازگار، چندبعدی و پل ارتباطی تحول';
    }
  }

  /// محاسبه دقیق عدد مسیر زندگی (Life Path Number: 1..9) از تاریخ تولد شمسی
  static int getLifePathNumber(JalaliDate birthDate) {
    final digits = '${birthDate.year}${birthDate.month}${birthDate.day}'.split('').map(int.parse);
    int sum = digits.reduce((a, b) => a + b);
    while (sum > 9) {
      sum = '$sum'.split('').map(int.parse).reduce((a, b) => a + b);
    }
    return sum;
  }

  /// محاسبه عدد سال شخصی (Personal Year Number: 1..9) در سال جاری شمسی
  static int getPersonalYearNumber(JalaliDate birthDate, [JalaliDate? today]) {
    final now = today ?? JalaliDate.now();
    final digits = '${now.year}${birthDate.month}${birthDate.day}'.split('').map(int.parse);
    int sum = digits.reduce((a, b) => a + b);
    while (sum > 9) {
      sum = '$sum'.split('').map(int.parse).reduce((a, b) => a + b);
    }
    return sum;
  }

  /// محاسبه برج قمری زادروز و فاز ماه در لحظه تولد کاربر
  static Map<String, String> getBirthMoonProfile(JalaliDate birthDate) {
    final dt = birthDate.toDateTime();
    // ظهر روز تولد به وقت ایران (۱۲:۰۰ محلی ~ ۰۸:۳۰ UTC)
    final utcNoon = DateTime.utc(dt.year, dt.month, dt.day, 8, 30);
    final moon = getMoonPhase(utcNoon);
    final lunar = getLunarZodiacStatus(utcNoon);

    const moonSignTraits = [
      'روحی پرشور، شجاع، رک‌گو و سرشار از انگیزه برای تجربه‌های تازه؛ در احساسات صادق و بی‌ریا هستید.',
      'قلبی آرام، وفادار، زیبایی‌دوست و عاشق امنیت خاطر؛ در سختی‌ها تکیه‌گاه امن اطرافیان می‌شوید.',
      'ذهنی تیزهوش، کنجکاو، خوش‌سخن و اجتماعی؛ احساسات را از مسیر گفت‌وگو، مطالعه و تنوع درک می‌کنید.',
      'عمیقاً مهربان، خانواده‌دوست، شهودی و دارای حافظه عاطفی فوق‌العاده قوی؛ خانه پناهگاه مقدس روح شماست.',
      'دلی سخاوتمند، گرم، باوقار و خلاق؛ در عشق تمام‌قد مایه می‌گذارید و روحیه‌ای الهام‌بخش دارید.',
      'دقیق، دلسوز، نکته‌سنج و مسئولیت‌پذیر؛ محبت واقعی را نه در شعار، بلکه در عمل و حمایت ملموس نشان می‌دهید.',
      'صلح‌جو، باظرافت، هنردوست و عاشق عدالت و تعادل؛ از تنش گریزانید و هارمونی بی‌نظیری در جمع می‌سازید.',
      'ژرف‌نگر، رازدار، پرجاذبه و دارای حس ششم بسیار قوی؛ سطحی‌نگری در دل شما جایی ندارد و دلبستگی‌تان عمیق است.',
      'خوش‌بین، حقیقت‌جو، آزاداندیش و اهل سفر و معنا؛ افق دید وسیعی دارید و امید را در دل‌ها زنده می‌کنید.',
      'صبور، خویشتن‌دار، اصیل و آینده‌نگر؛ در بحران‌ها خونسردترین فرد جمع هستید و به تعهدات قلبی‌تان پایبند می‌مانید.',
      'مستقل، انسان‌دوست، نوگرا و خلاق؛ نگاهی فراتر از زمانه خود دارید و برای آزادی فکری ارزش بالایی قائلید.',
      'لطیف، شاعرپیشه، همدل و الهام‌گیرنده از عالم معنا؛ مرز شهود و رویا در روح زلال شما بسیار پررنگ است.',
    ];

    return {
      'signName': lunar.signName,
      'signSymbol': lunar.signSymbol,
      'degree': lunar.degreeInSign.toStringAsFixed(1),
      'phaseName': moon.phaseName,
      'phaseEmoji': moon.emoji,
      'illumination': '${moon.illuminationPercent}',
      'emotionalTrait': moonSignTraits[lunar.signIndex],
    };
  }

  /// محاسبه طالع ساعتی (طالع طلوع / Ascendant) بر اساس ماه تولد و بازه ساعت تولد
  /// هر ۲ ساعت یک برج از افق شرقی طلوع می‌کند؛ در ساعت طلوع آفتاب (۶ تا ۸ صبح)، طالع برابر با همان برج خورشیدی ماه تولد است.
  static Map<String, String> getRisingSign(int birthMonth, int twoHourSlotIndex) {
    // twoHourSlotIndex: 0 => 06..08, 1 => 08..10, ..., 11 => 04..06
    final idx = ((birthMonth - 1) + twoHourSlotIndex) % 12;
    const risingDescriptions = [
      'چهره‌ای پرانرژی، مصمم و پیشرو در برخورد اول؛ دیگران شما را فردی قاطع، شجاع و پرجنب‌وجوش می‌بینند.',
      'وقار آرام، صدای دلنشین و حضور اطمینان‌بخش؛ در نگاه اول فردی اصیل، خوش‌سلیقه و قابل اتکا به نظر می‌رسید.',
      'برخوردی صمیمی، هوشمند، خوش‌برخورد و جوان‌دل؛ خیلی سریع با آدم‌ها ارتباط می‌گیرید و مجلس‌گرم‌کن هستید.',
      'نگاهی مهربان، نجیب و همدلانه؛ اطرافیان در همان دیدار نخست حس امنیت و صمیمیت عجیبی کنار شما دارند.',
      'کاریزمای درخشان، گام‌های استوار و اعتمادبه‌نفس طبیعی؛ به محض ورود به جمع توجه و احترام را جلب می‌کنید.',
      'ظاهری آراسته، متین، دقیق و مبادی آداب؛ دیگران روی هوش تحلیلی و نظم فکری شما حساب ویژه‌ای باز می‌کنند.',
      'جذابیت دلنشین، لبخند مؤدبانه و منش دیپلماتیک؛ در ایجاد تفاهم و زیبایی ظاهری زبانزد اطرافیان هستید.',
      'نگاهی نافذ، رازآلود و پرجذبه؛ دیگران متوجه عمق شخصیت و اراده پولادین پشت سکوت آرام شما می‌شوند.',
      'چهره‌ای گشاده، پرشور، صادق و الهام‌بخش؛ انرژی مثبت و نگاه امیدوارانه شما به سرعت به جمع منتقل می‌شود.',
      'منشی جدی، پخته، باپرستیژ و مسئولیت‌پذیر؛ خیلی زودتر از سنتان به عنوان فردی کاردان و مدیر شناخته می‌شوید.',
      'سبکی منحصربه‌فرد، مستقل و متفاوت از کلیشه‌ها؛ به عنوان فردی روشن‌فکر، خلاق و خوش‌فکر در ذهن می‌مانید.',
      'حضوری آرامش‌بخش، هنرمندانه و مهربان؛ لطافت رفتار و فروتنی شما دل‌ها را به نرمی جذب می‌کند.',
    ];

    return {
      'signName': burjNames[idx],
      'signSymbol': burjSymbols[idx],
      'persona': risingDescriptions[idx],
    };
  }

  /// طالع سیاره روز هفته تولد (کوکب حاکم بر روز به دنیا آمدن)
  static Map<String, String> getBirthWeekdayRuler(JalaliDate birthDate) {
    final wd = birthDate.toDateTime().weekday;
    switch (wd) {
      case DateTime.saturday:
        return {
          'day': 'شنبه',
          'planet': 'کیوان (زحل) 🪐',
          'gift': 'متولدین شنبه دارای اراده‌ای استوار، خرد عمیق، نظم ذاتی و توانایی ساختن امپراتوری شخصی خود از صفر هستند.',
        };
      case DateTime.sunday:
        return {
          'day': 'یک‌شنبه',
          'planet': 'خورشید تابناک ☀️',
          'gift': 'متولدین یک‌شنبه زیر پرتو شمس به دنیا آمده‌اند؛ سرشار از عزت‌نفس، سخاوت، خلاقیت و استعداد ذاتی رهبری و درخشش.',
        };
      case DateTime.monday:
        return {
          'day': 'دوشنبه',
          'planet': 'ماه نقره‌فام 🌙',
          'gift': 'متولدین دوشنبه از موهبت شهود قوی، هوش هیجانی بالا، مهربانی اصیل و قدرت سازگاری شگفت‌انگیز برخوردارند.',
        };
      case DateTime.tuesday:
        return {
          'day': 'سه‌شنبه',
          'planet': 'بهرام (مریخ) ♂️',
          'gift': 'متولدین سه‌شنبه شجاع، پرانرژی، پیشگام و اهل عمل هستند و در برابر هیچ مانعی میدان را خالی نمی‌کنند.',
        };
      case DateTime.wednesday:
        return {
          'day': 'چهارشنبه',
          'planet': 'تیر (عطارد) ☿',
          'gift': 'متولدین چهارشنبه ذهنی تیزبین، بیان اثرگذار، استعداد یادگیری سریع و شم تجاری و ارتباطی کم‌نظیری دارند.',
        };
      case DateTime.thursday:
        return {
          'day': 'پنج‌شنبه',
          'planet': 'هرمز (مشتری — سعد اکبر) ♃',
          'gift': 'متولدین پنج‌شنبه زیر نظر سیاره خوش‌اقبالی زاده شده‌اند؛ خوش‌قدم، بلندنظر، خیرخواه و مستعد برکت و توسعه در زندگی.',
        };
      default:
        return {
          'day': 'جمعه',
          'planet': 'ناهید (زهره — سعد اصغر) ♀️',
          'gift': 'متولدین جمعه روحی هنردوست، دلربا، صلح‌آفرین و سرشار از مهر دارند و زیبایی و برکت را به زندگی خود جذب می‌کنند.',
        };
    }
  }

  /// طالع درخت مقدس زادروز (بر اساس چرخه کهن درختان سرشت تولد)
  static Map<String, String> getBirthSacredTree(JalaliDate birthDate) {
    final m = birthDate.month;
    final d = birthDate.day;
    if (m == 1 && d <= 15) {
      return {'tree': 'سرو آزاد 🌲', 'trait': 'آزاده، سربلند، مستقیم‌گو و مقاوم در برابر طوفان‌های روزگار؛ هرگز اصالت خود را معامله نمی‌کنید.'};
    } else if (m == 1) {
      return {'tree': 'بادام شکوفه‌دار 🌸', 'trait': 'مبشر امید و نوآوری، دارای ذوق ظریف و انرژی جوانی بی‌پایان که به هر جمعی طراوت می‌بخشد.'};
    } else if (m == 2 && d <= 15) {
      return {'tree': 'گردوی کهنسال 🌳', 'trait': 'پرصلابت، عمیق، استراتژیست و پربار؛ ظاهر آرامی دارید اما درنتان گنجینه‌ای از ایده و تدبیر است.'};
    } else if (m == 2) {
      return {'tree': 'نارنج خوش‌عطر 🍊', 'trait': 'مهربان، وفادار، صلح‌دوست و خوش‌مشرب؛ حضور شما عطر آرامش و امنیت را در خانواده می‌پراکند.'};
    } else if (m == 3 && d <= 15) {
      return {'tree': 'سپیدار بلند 🍃', 'trait': 'تیزهوش، سریع‌الانتقال، آینده‌نگر و عاشق آزادی؛ ذهن شما همواره چند گام جلوتر از زمان حرکت می‌کند.'};
    } else if (m == 3) {
      return {'tree': 'انجیر پربرکت 🌿', 'trait': 'حکیم، خانواده‌دوست، خوش‌ذوق و عمل‌گرا؛ هم از خرد زندگی بهره دارید و هم از شیرینی لحظه‌ها.'};
    } else if (m == 4 && d <= 15) {
      return {'tree': 'سیب بهشتی 🍎', 'trait': 'سرشار از مهر، عاطفه زلال، جاذبه قلبی و تخیل خلاق؛ عشق محور اصلی تصمیم‌های بزرگ زندگی شماست.'};
    } else if (m == 4) {
      return {'tree': 'بید مجنون 🌾', 'trait': 'شهودی، هنرمند، لطیف و در عین حال بسیار منعطف؛ با نرمی از سخت‌ترین بحران‌ها به سلامت عبور می‌کنید.'};
    } else if (m == 5 && d <= 15) {
      return {'tree': 'بلوط شاهانه 🌳', 'trait': 'مقتدر، سخاوتمند، شجاع و حامی دیگران؛ همچون ستونی محکم پناهگاه عزیزان و رهبر طبیعی جمع هستید.'};
    } else if (m == 5) {
      return {'tree': 'فندق اسرارآمیز 🌰', 'trait': 'دارای هوش شهودی بالا، کاریزمای خاص و توان نفوذ در دل‌ها؛ با کمترین امکانات بهترین نتیجه را می‌سازید.'};
    } else if (m == 6 && d <= 15) {
      return {'tree': 'زیتون صلح‌جو 🫒', 'trait': 'خردمند، متعادل، منصف و شفابخش؛ حضور آرام شما گره‌گشای اختلاف‌ها و مایه برکت پایدار است.'};
    } else if (m == 6) {
      return {'tree': 'افرای خوش‌نگار 🍁', 'trait': 'دقیق، کمال‌گرا، خوش‌قریحه و دارای حافظه درخشان؛ به کارهایتان امضای کیفیت و ظرافت می‌زنید.'};
    } else if (m == 7) {
      return {'tree': 'شمشاد همیشه‌سبز 🌱', 'trait': 'باوقار، خوش‌سلیقه، عادل و دیپلماتیک؛ همواره تعادل و زیبایی را در محیط کار و زندگی حفظ می‌کنید.'};
    } else if (m == 8) {
      return {'tree': 'انار یاقوتی  pomegranate'.replaceAll(' pomegranate', ' 🌺'), 'trait': 'پرجاذبه، رازدار، پرشور و تحول‌آفرین؛ درون شما پر از یاقوت‌های استعداد و اراده خستگی‌ناپذیر است.'};
    } else if (m == 9) {
      return {'tree': 'چنار سرافراز 🍂', 'trait': 'بلندهمت، فلسفی، سخاوتمند و عاشق سفر و افق‌های بزرگ؛ بخت بلند در بزنگاه‌ها یار شماست.'};
    } else if (m == 10) {
      return {'tree': 'کاج کوهستان 🌲', 'trait': 'صبور، هدفمند، بردبار و شکست‌ناپذیر در سرمای سختی‌ها؛ قله‌های موفقیت را گام‌به‌گام فتح می‌کنید.'};
    } else if (m == 11) {
      return {'tree': 'سدر آسمانی 🌿', 'trait': 'نوآور، انسان‌دوست، مستقل و الهام‌بخش؛ ایده‌های بکر شما فراتر از چارچوب‌های معمول است.'};
    } else {
      return {'tree': 'نیلوفر آبی (تاک بهاری) 🌸', 'trait': 'رویاپرداز، باصفا، شهودی و مهربان؛ حتی در محیط‌های دشوار نیز پاکی و زیبایی روح خود را شکوفا می‌کنید.'};
    }
  }
}
