import 'dart:math';

/// دقیق‌ترین مبدل دوطرفه تقویم جلالی (خورشیدی) و میلادی
/// همراه با محاسبات برج فلکی، حیوان سال و عنصر چهارگانه
class JalaliDate {
  final int year;
  final int month;
  final int day;

  const JalaliDate(this.year, this.month, this.day);

  static const List<String> monthNames = [
    'فروردین',
    'اردیبهشت',
    'خرداد',
    'تیر',
    'مرداد',
    'شهریور',
    'مهر',
    'آبان',
    'آذر',
    'دی',
    'بهمن',
    'اسفند',
  ];

  static const List<String> weekDayNames = [
    'دوشنبه',
    'سه‌شنبه',
    'چهارشنبه',
    'پنج‌شنبه',
    'جمعه',
    'شنبه',
    'یک‌شنبه',
  ];

  factory JalaliDate.now() {
    return JalaliDate.fromDateTime(DateTime.now());
  }

  factory JalaliDate.fromDateTime(DateTime dt) {
    int gy = dt.year;
    int gm = dt.month;
    int gd = dt.day;
    List<int> g_d_m = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334];
    int gy2 = (gm > 2) ? (gy + 1) : gy;
    int days = 355666 +
        (365 * gy) +
        ((gy2 + 3) ~/ 4) -
        ((gy2 + 99) ~/ 100) +
        ((gy2 + 399) ~/ 400) +
        gd +
        g_d_m[gm - 1];
    int jy = -1595 + (33 * (days ~/ 12053));
    days %= 12053;
    jy += 4 * (days ~/ 1461);
    days %= 1461;
    if (days > 365) {
      jy += (days - 1) ~/ 365;
      days = (days - 1) % 365;
    }
    int jm = (days < 186) ? 1 + (days ~/ 31) : 7 + ((days - 186) ~/ 30);
    int jd = 1 + ((days < 186) ? (days % 31) : ((days - 186) % 30));
    return JalaliDate(jy, jm, jd);
  }

  DateTime toDateTime() {
    int jy = year + 1595;
    int days = -355668 +
        (365 * jy) +
        ((jy ~/ 33) * 8) +
        (((jy % 33) + 3) ~/ 4) +
        day +
        ((month < 7) ? (month - 1) * 31 : ((month - 7) * 30) + 186);
    int gy = 400 * (days ~/ 146097);
    days %= 146097;
    if (days > 36524) {
      gy += 100 * (--days ~/ 36524);
      days %= 36524;
      if (days >= 365) days++;
    }
    gy += 4 * (days ~/ 1461);
    days %= 1461;
    if (days > 365) {
      gy += (days - 1) ~/ 365;
      days = (days - 1) % 365;
    }
    int gd = days + 1;
    bool leap = ((gy % 4 == 0 && gy % 100 != 0) || (gy % 400 == 0));
    List<int> sal_a = [0, 31, leap ? 29 : 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
    int gm = 0;
    while (gm < 13 && gd > sal_a[gm]) {
      gd -= sal_a[gm];
      gm++;
    }
    return DateTime(gy, gm, gd);
  }

  static bool isLeapJalali(int jy) {
    int r = (jy + 1595) % 33;
    return [1, 5, 9, 13, 17, 22, 26, 30].contains(r);
  }

  static int daysInMonth(int jy, int jm) {
    if (jm <= 6) return 31;
    if (jm <= 11) return 30;
    return isLeapJalali(jy) ? 30 : 29;
  }

  String get monthName => monthNames[(month - 1).clamp(0, 11)];

  String get weekDayName {
    final dt = toDateTime();
    return weekDayNames[(dt.weekday - 1).clamp(0, 6)];
  }

  String formatFull() {
    return '${toPersianDigits('$day')} $monthName ${toPersianDigits('$year')}';
  }

  String formatWithWeekDay() {
    return '$weekDayName، ${toPersianDigits('$day')} $monthName ${toPersianDigits('$year')}';
  }

  String formatCompact() {
    final m = month.toString().padLeft(2, '0');
    final d = day.toString().padLeft(2, '0');
    return toPersianDigits('$year/$m/$d');
  }

  int get age {
    final now = JalaliDate.now();
    int a = now.year - year;
    if (now.month < month || (now.month == month && now.day < day)) {
      a--;
    }
    return max(0, a);
  }

  int get daysUntilNextBirthday {
    final nowDt = DateTime.now();
    final today = DateTime(nowDt.year, nowDt.month, nowDt.day);
    final nowJalali = JalaliDate.fromDateTime(today);
    int targetYear = nowJalali.year;
    int validDay = min(day, daysInMonth(targetYear, month));
    DateTime nextBday = JalaliDate(targetYear, month, validDay).toDateTime();
    if (nextBday.isBefore(today)) {
      targetYear++;
      validDay = min(day, daysInMonth(targetYear, month));
      nextBday = JalaliDate(targetYear, month, validDay).toDateTime();
    }
    return nextBday.difference(today).inDays;
  }

  /// شاخص حیوان سال از ۰ تا ۱۱ (موش، گاو، ببر، خرگوش، اژدها، مار، اسب، بز، میمون، خروس، سگ، خوک)
  /// سال ۱۴۰۳ اژدها (شاخص ۴)، ۱۴۰۴ مار (۵)، ۱۴۰۵ اسب (۶)
  int get chineseAnimalIndex {
    final gyApprox = year + 621;
    int idx = (gyApprox - 1900) % 12;
    if (idx < 0) idx += 12;
    return idx;
  }

  /// عنصر چهارگانه ماه تولد شمسی (۰: آتش، ۱: خاک، ۲: باد، ۳: آب)
  int get elementIndex {
    // فروردین(آتش)، اردیبهشت(خاک)، خرداد(باد)، تیر(آب)، مرداد(آتش)، شهریور(خاک)، مهر(باد)، آبان(آب)، آذر(آتش)، دی(خاک)، بهمن(باد)، اسفند(آب)
    return (month - 1) % 4;
  }

  static String toPersianDigits(String input) {
    const en = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const fa = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
    String out = input;
    for (int i = 0; i < 10; i++) {
      out = out.replaceAll(en[i], fa[i]);
    }
    return out;
  }
}
