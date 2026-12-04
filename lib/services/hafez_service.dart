import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import '../utils/jalali_date.dart';

class FullHafezGhazal {
  final int number;
  final List<String> verses;
  final String interpretation;
  final String wisdomAdvice;

  const FullHafezGhazal({
    required this.number,
    required this.verses,
    required this.interpretation,
    required this.wisdomAdvice,
  });

  String get title =>
      'غزل شماره ${JalaliDate.toPersianDigits('$number')} — ${verses.isNotEmpty ? verses.first : ''}';

  String get matla => verses.length >= 2 ? '${verses[0]} / ${verses[1]}' : (verses.isNotEmpty ? verses[0] : '');

  int get coupletCount => verses.length ~/ 2;

  /// استخراج بیت شاهد (بیت کلیدی گره‌گشا در غزل بر اساس نیت)
  List<String> getShahedCouplet(int seed) {
    if (verses.length < 2) return verses;
    final totalCouplets = verses.length ~/ 2;
    // معمولاً ابیات میانی تا ماقبل تخلص، شاه‌بیت غزل‌اند
    final idx = (seed.abs() % totalCouplets);
    return [verses[idx * 2], verses[idx * 2 + 1]];
  }

  factory FullHafezGhazal.fromJson(Map<String, dynamic> json) {
    return FullHafezGhazal(
      number: json['n'] as int,
      verses: (json['v'] as List<dynamic>).map((e) => e.toString()).toList(),
      interpretation: (json['i'] as String?) ?? '',
      wisdomAdvice: (json['a'] as String?) ?? '',
    );
  }
}

class HafezService {
  static List<FullHafezGhazal>? _cachedGhazals;

  static Future<List<FullHafezGhazal>> loadAllGhazals() async {
    if (_cachedGhazals != null && _cachedGhazals!.isNotEmpty) {
      return _cachedGhazals!;
    }
    final raw = await rootBundle.loadString('assets/data/hafez_full.json');
    final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
    _cachedGhazals = decoded
        .map((item) => FullHafezGhazal.fromJson(item as Map<String, dynamic>))
        .toList();
    return _cachedGhazals!;
  }

  static Future<FullHafezGhazal> drawRandomGhazal() async {
    final all = await loadAllGhazals();
    final rnd = Random.secure();
    return all[rnd.nextInt(all.length)];
  }

  static Future<FullHafezGhazal> getByNumber(int number) async {
    final all = await loadAllGhazals();
    final idx = (number - 1).clamp(0, all.length - 1);
    return all[idx];
  }

  /// تحلیل مکمل بر اساس موضوع نیت کاربر
  static String getIntentionSpecificNote(String intentionCategory, FullHafezGhazal ghazal) {
    final text = '${ghazal.verses.join(' ')} ${ghazal.interpretation}';
    final isPatienceHeavy = text.contains('صبر') || text.contains('انتظار') || text.contains('غم مخور');
    final isActionHeavy = text.contains('همت') || text.contains('بیا') || text.contains('سعی') || text.contains('وقت');

    switch (intentionCategory) {
      case 'love':
        return isPatienceHeavy
            ? '💞 در نیت عاطفی و وصال: پیوند قلبی اصیلی در جریان است؛ با پرهیز از گلایه و حفظ وقار و صبوری، کدورت یا فاصله به شیرینی دیدار تبدیل می‌شود.'
            : '💞 در نیت عاطفی و وصال: صداقت کلام و پیش‌قدم شدن با مهربانی، گرمای تازه‌ای به رابطه می‌بخشد و ستاره مهر به سود شما می‌درخشد.';
      case 'career':
        return isActionHeavy
            ? '💼 در نیت کار، رزق و معامله: زمان اقدام حساب‌شده و استفاده از مشورت افراد کاردان است؛ برکت مالی این نیت با پیگیری جدی به ثمر می‌نشیند.'
            : '💼 در نیت کار، رزق و معامله: از شتاب‌زدگی و افشای جزئیات مالی نزد افراد نامطمئن خودداری کنید؛ گشایش تدریجی اما بسیار مطمئن در راه است.';
      case 'travel':
        return '🧭 در نیت سفر و جابه‌جایی: حرکت و تغییر فضا برایتان با خیر، تجربه تازه و سبکی روح همراه است؛ پیش از حرکت صدقه‌ای کنار بگذارید و با دل روشن عازم شوید.';
      case 'knot':
        return '🗝️ در نیت گشایش گره و حاجت: کلید باز شدن این مسئله در ترکیب «توکل قلبی» با «حفظ رازداری» نهفته است؛ از جایی که گمان نمی‌برید فرجی روشن می‌رسد.';
      default:
        return '✨ پیام ویژه نیت قلبی شما: به نشانه نخستین بیتی که چشمتان بر آن درنگ کرد اعتماد کنید؛ خیر و صلاح شما در امیدواری، درستی کردار و آرامش دل است.';
    }
  }
}
