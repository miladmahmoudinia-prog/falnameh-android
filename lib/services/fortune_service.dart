import '../models/fortune_model.dart';

class FortuneService {
  static final List<FortuneType> fortuneTypes = [
    FortuneType(
      id: 'birthday',
      title: 'فال ماه تولد',
      description: 'بر اساس ماه تولد شمسی شما',
      icon: '🎂',
      color: '#FF6B6B',
    ),
    FortuneType(
      id: 'animal',
      title: 'سال حیوان',
      description: 'بر اساس سال تولد و حیوان سال',
      icon: '🐉',
      color: '#4ECDC4',
    ),
    FortuneType(
      id: 'zodiac',
      title: 'ستاره‌شناسی',
      description: 'بر اساس تاریخ و زمان تولد',
      icon: '♈',
      color: '#95E1D3',
    ),
    FortuneType(
      id: 'marriage',
      title: 'فال ازدواج',
      description: 'سازگاری و آینده ازدواجی',
      icon: '💍',
      color: '#F38181',
    ),
    FortuneType(
      id: 'daily',
      title: 'فال روزانه',
      description: 'فال‌های روزانه و نکات روز',
      icon: '🌟',
      color: '#FFD93D',
    ),
    FortuneType(
      id: 'coffee',
      title: 'فال قهوه',
      description: 'تعبیر و تفسیر نقوش قهوه',
      icon: '☕',
      color: '#8B4513',
    ),
    FortuneType(
      id: 'hafez',
      title: 'فال حافظ',
      description: 'استخاره از دیوان حافظ',
      icon: '📖',
      color: '#6C5CE7',
    ),
    FortuneType(
      id: 'cards',
      title: 'فال تاروت',
      description: 'تاروت و کارت‌های فال',
      icon: '🃏',
      color: '#A29BFE',
    ),
  ];

  static const Map<int, BirthdayFortune> birthdayFortunes = {
    1: BirthdayFortune(
      month: '۱',
      monthName: 'فروردین',
      title: 'فروردینی‌ها',
      description: 'متولدین فروردین افرادی شجاع، پرتلاش و طموح‌دار هستند.',
      personality: 'رهبر متولد، شجاع، پرانرژی، مستقل‌خیال',
      compatibility: 'تیر، سنبله، قوس',
      luckyColor: 'قرمز',
      luckyNumber: '۱',
      stone: 'الماس',
    ),
    2: BirthdayFortune(
      month: '۲',
      monthName: 'اردیبهشت',
      title: 'اردیبهشتی‌ها',
      description: 'اردیبهشتی‌ها هنرمند و حساس‌طبع هستند.',
      personality: 'هنرمند، حساس، اهل زیبایی، محبوب',
      compatibility: 'سرطان، عقرب، ماهی',
      luckyColor: 'نارنجی',
      luckyNumber: '۲',
      stone: 'مرجان',
    ),
    3: BirthdayFortune(
      month: '۳',
      monthName: 'خرداد',
      title: 'خردادی‌ها',
      description: 'خردادی‌ها ذهن کنجکاو و فضولی دارند.',
      personality: 'کنجکاو، هوشمند، برقرار، دوست‌داشتنی',
      compatibility: 'جوزا، دلو، میزان',
      luckyColor: 'زرد',
      luckyNumber: '۵',
      stone: 'زمرد',
    ),
    4: BirthdayFortune(
      month: '۴',
      monthName: 'تیر',
      title: 'تیری‌ها',
      description: 'تیری‌ها حساس و عاشق‌طبع هستند.',
      personality: 'حساس، محبوب، پذیر، عاشق‌طبع',
      compatibility: 'سرطان، عقرب، ماهی',
      luckyColor: 'سفید',
      luckyNumber: '۲',
      stone: 'مرجان سفید',
    ),
    5: BirthdayFortune(
      month: '۵',
      monthName: 'مهر',
      title: 'مهری‌ها',
      description: 'مهری‌ها اراده‌ای قوی و رهبری دارند.',
      personality: 'قدرتمند، پرافتخار، مجذاب، رهبر',
      compatibility: 'قوس، شیر، میزان',
      luckyColor: 'طلایی',
      luckyNumber: '۵',
      stone: 'یاقوت',
    ),
    6: BirthdayFortune(
      month: '۶',
      monthName: 'آبان',
      title: 'آبانی‌ها',
      description: 'آبانی‌ها تحلیل‌گر و دقیق‌کار هستند.',
      personality: 'دقیق، تحلیل‌گر، مرتب، معقول',
      compatibility: 'عقرب، ماهی، دلو',
      luckyColor: 'سبز',
      luckyNumber: '۳',
      stone: 'زبرجد',
    ),
    7: BirthdayFortune(
      month: '۷',
      monthName: 'آذر',
      title: 'آذری‌ها',
      description: 'آذری‌ها خوش‌برخورد و ماجراجوی هستند.',
      personality: 'ماجراجو، مرح، آزادپسند، شاد',
      compatibility: 'قوس، شیر، میزان',
      luckyColor: 'آبی',
      luckyNumber: '۳',
      stone: 'تورمالین',
    ),
    8: BirthdayFortune(
      month: '۸',
      monthName: 'دی',
      title: 'دی‌ها',
      description: 'دی‌ها دارای قدرت و اراده قوی هستند.',
      personality: 'قدرتمند، امن‌کننده، کنترل‌کننده، کار‌آمد',
      compatibility: 'عقرب، ماهی، سرطان',
      luckyColor: 'سیاه',
      luckyNumber: '۸',
      stone: 'گارنت',
    ),
    9: BirthdayFortune(
      month: '۹',
      monthName: 'بهمن',
      title: 'بهمنی‌ها',
      description: 'بهمنی‌ها انساندوست و آزادپسند هستند.',
      personality: 'انساندوست، آزادخواه، هوشمند، مختلف‌الرای',
      compatibility: 'دلو، میزان، شیر',
      luckyColor: 'سبز فیروزه‌ای',
      luckyNumber: '۴',
      stone: 'تورمالین سبز',
    ),
    10: BirthdayFortune(
      month: '۱۰',
      monthName: 'اسفند',
      title: 'اسفندی‌ها',
      description: 'اسفندی‌ها رازکی و حساس‌طبع هستند.',
      personality: 'رازکی، حساس، رؤیاپرداز، شاعرانه',
      compatibility: 'ماهی، دلو، سرطان',
      luckyColor: 'بنفش',
      luckyNumber: '۷',
      stone: 'آمتیست',
    ),
    11: BirthdayFortune(
      month: '۱۱',
      monthName: 'شهریور',
      title: 'شهریوری‌ها',
      description: 'شهریوری‌ها عملی و منطقی هستند.',
      personality: 'عملی، منطقی، دقیق، باپایه',
      compatibility: 'عقرب، ماهی، دلو',
      luckyColor: 'قهوه‌ای',
      luckyNumber: '۶',
      stone: 'تیغریک',
    ),
    12: BirthdayFortune(
      month: '۱۲',
      monthName: 'اردیبهشت',
      title: 'اسفندی‌ها',
      description: 'متولدین اسفند افرادی تخیل‌پرور و هنرمند هستند.',
      personality: 'تخیل‌پرور، هنرمند، رؤیاپرداز، شاعرانه',
      compatibility: 'ماهی، دلو، سرطان',
      luckyColor: 'بنفش',
      luckyNumber: '۹',
      stone: 'آمتیست',
    ),
  };

  static String getZodiacSign(int month, int day) {
    if ((month == 3 && day >= 21) || (month == 4 && day <= 19)) {
      return 'برج فروردین (قوچ)';
    } else if ((month == 4 && day >= 20) || (month == 5 && day <= 20)) {
      return 'برج اردیبهشت (گاو)';
    } else if ((month == 5 && day >= 21) || (month == 6 && day <= 21)) {
      return 'برج خرداد (دوقلو)';
    } else if ((month == 6 && day >= 22) || (month == 7 && day <= 22)) {
      return 'برج تیر (سرطان)';
    } else if ((month == 7 && day >= 23) || (month == 8 && day <= 22)) {
      return 'برج مهر (شیر)';
    } else if ((month == 8 && day >= 23) || (month == 9 && day <= 22)) {
      return 'برج آبان (دوشیزه)';
    } else if ((month == 9 && day >= 23) || (month == 10 && day <= 23)) {
      return 'برج آذر (ترازو)';
    } else if ((month == 10 && day >= 24) || (month == 11 && day <= 21)) {
      return 'برج دی (عقرب)';
    } else if ((month == 11 && day >= 22) || (month == 12 && day <= 21)) {
      return 'برج بهمن (قوس)';
    } else if ((month == 12 && day >= 22) || (month == 1 && day <= 19)) {
      return 'برج اسفند (جدی)';
    } else if ((month == 1 && day >= 20) || (month == 2 && day <= 18)) {
      return 'برج فروردین (دلو)';
    } else if ((month == 2 && day >= 19) || (month == 3 && day <= 20)) {
      return 'برج اردیبهشت (ماهی)';
    }
    return 'نامشخص';
  }

  static String getChineseZodiac(int year) {
    final animals = [
      'موش',
      'گاو',
      'ببر',
      'خرگوش',
      'اژدها',
      'مار',
      'اسب',
      'بز',
      'میمون',
      'خروس',
      'سگ',
      'خوک'
    ];
    final index = (year - 1900) % 12;
    return animals[index];
  }

  static String getDailyFortune() {
    final fortunes = [
      'روز شما روز خوبی است، تصمیمات مهمی بگیرید',
      'توجه به سلامتی خود را بیشتر کنید',
      'روز برای کار و پیشرفت مناسب است',
      'خانواده‌تان نیاز به توجه دارد',
      'روز برای ریسک‌های محسوب مناسب نیست',
      'عشق و رومانس در راه است',
      'مالی بهتری در انتظار است',
      'صبر کنید، خوب‌ترین چیزها برای آخر است',
    ];
    return fortunes[DateTime.now().day % fortunes.length];
  }
}
