import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/birth_fortunes_data.dart';
import '../services/app_state_provider.dart';
import '../theme/app_theme.dart';
import '../utils/jalali_date.dart';
import '../widgets/jalali_birth_picker.dart';

class MarriageCompatibilityScreen extends StatefulWidget {
  const MarriageCompatibilityScreen({super.key});

  @override
  State<MarriageCompatibilityScreen> createState() => _MarriageCompatibilityScreenState();
}

class _MarriageCompatibilityScreenState extends State<MarriageCompatibilityScreen> {
  final TextEditingController _partnerNameController = TextEditingController();
  int _pYear = 1376;
  int _pMonth = 5;
  int _pDay = 15;
  bool _calculated = false;

  @override
  void dispose() {
    _partnerNameController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _computeCompatibility(JalaliDate uDate, JalaliDate pDate) {
    final uElem = uDate.elementIndex; // 0:آتش, 1:خاک, 2:باد, 3:آب
    final pElem = pDate.elementIndex;
    final uData = BirthFortunesRepository.getMonthData(uDate.month);
    final pData = BirthFortunesRepository.getMonthData(pDate.month);
    final uAnimal = BirthFortunesRepository.getAnimalData(uDate.chineseAnimalIndex);
    final pAnimal = BirthFortunesRepository.getAnimalData(pDate.chineseAnimalIndex);

    int emotionalScore = 76;
    int intellectualScore = 78;
    int stabilityScore = 75;

    // سازگاری عناصر چهارگانه (آتش+باد عالی، خاک+آب عالی، هم‌عنصر بسیار هماهنگ)
    if (uElem == pElem) {
      emotionalScore += 16;
      intellectualScore += 15;
      stabilityScore += 12;
    } else if ((uElem == 0 && pElem == 2) ||
        (uElem == 2 && pElem == 0) ||
        (uElem == 1 && pElem == 3) ||
        (uElem == 3 && pElem == 1)) {
      emotionalScore += 18;
      intellectualScore += 16;
      stabilityScore += 17;
    } else {
      // عناصر مکملِ چالشی اما جذاب
      emotionalScore += 10;
      intellectualScore += 9;
      stabilityScore += 11;
    }

    // سازگاری حیوان سال
    if (uAnimal.compatibleAnimals.contains(pAnimal.name.split(' ').first)) {
      stabilityScore += 6;
      emotionalScore += 4;
    }

    emotionalScore = emotionalScore.clamp(68, 99);
    intellectualScore = intellectualScore.clamp(70, 98);
    stabilityScore = stabilityScore.clamp(69, 99);
    final total = ((emotionalScore + intellectualScore + stabilityScore) / 3).round();

    String verdict;
    String analysis;
    String goldenKey;

    if (total >= 90) {
      verdict = 'پیوند طلایی و هم‌افزایی کم‌نظیر ستارگان';
      analysis =
          'هم‌نشینی عنصر «${uData.element}» (${uData.monthName}) با عنصر «${pData.element}» (${pData.monthName}) یکی از هماهنگ‌ترین پیوندهای دایره البروج را می‌سازد! شما بدون نیاز به توضیح طولانی، زبان دل و دغدغه‌های یکدیگر را درک می‌کنید و در کنار هم انرژی حیاتی و برکت زندگی‌تان چندبرابر می‌شود.';
      goldenKey =
          'حفظ فضای رشد فردی در کنار صمیمیت عمیق و ساختن اهداف مالی و سفرهای مشترک، این رابطه را به الگویی ماندگار تبدیل می‌کند.';
    } else if (total >= 82) {
      verdict = 'سازگاری گرم، مکمل و آینده‌دار';
      analysis =
          'پیوند متولد «${uData.monthName}» با متولد «${pData.monthName}» ترکیبی متعادل از شباهت‌های دلنشین و تفاوت‌های مکمل است. هر جا یکی از شما شتاب کند، دیگری با درایت تعادل می‌سازد و هم‌نشینی نمادهای سال «${uAnimal.name}» و «${pAnimal.name}» پایه استواری برای ساختن آینده مشترک فراهم می‌کند.';
      goldenKey =
          'گفت‌وگوی شفاف هنگام تصمیم‌های مهم و قدردانی کلامی روزانه، شیرینی این پیوند را همواره تازه نگه می‌دارد.';
    } else {
      verdict = 'پیوند پرجاذبهِ قطب‌های متفاوت (نیازمند درک متقابل)';
      analysis =
          'عنصر «${uData.element}» و عنصر «${pData.element}» از دو دریچه متفاوت به جهان می‌نگرند؛ همین تفاوت در آغاز جاذبه نیرومندی ایجاد می‌کند و می‌تواند نقطه‌ضعف‌های هر دو طرف را پوشش دهد، به شرط آنکه هیچ‌یک درصدد تغییر دادن سرشت ذاتی دیگری برنیاید.';
      goldenKey =
          'احترام به تفاوت سلیقه‌ها، پرهیز از لجاجت در بحث‌های کوچک و توافق بر سر مدیریت مالی، راز شکوفایی این رابطه است.';
    }

    return {
      'total': total,
      'emotional': emotionalScore,
      'intellectual': intellectualScore,
      'stability': stabilityScore,
      'verdict': verdict,
      'analysis': analysis,
      'goldenKey': goldenKey,
      'uData': uData,
      'pData': pData,
      'uAnimal': uAnimal,
      'pAnimal': pAnimal,
    };
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<AppStateProvider>().profile!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pDate = JalaliDate(_pYear, _pMonth, _pDay);
    final res = _computeCompatibility(profile.birthDate, pDate);
    final partnerDisplay = _partnerNameController.text.trim().isEmpty
        ? 'یار مورد نظر'
        : _partnerNameController.text.trim();

    return Scaffold(
      appBar: AppBar(title: const Text('فال ازدواج و تطابق ستارگان')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.favorite_rounded, color: Colors.pinkAccent),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'طرف اول: ${profile.displayName} (${profile.birthDate.formatFull()})',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  const Text(
                    'مشخصات طرف دوم (نامزد، همسر یا فرد مورد نظر):',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _partnerNameController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: 'نام طرف مقابل (اختیاری)',
                      prefixIcon: const Icon(Icons.favorite_border_rounded, color: AppTheme.royalGold),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                  const SizedBox(height: 14),
                  JalaliBirthPicker(
                    selectedYear: _pYear,
                    selectedMonth: _pMonth,
                    selectedDay: _pDay,
                    onChanged: (y, m, d) {
                      setState(() {
                        _pYear = y;
                        _pMonth = m;
                        _pDay = d;
                      });
                    },
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    onPressed: () => setState(() => _calculated = true),
                    icon: const Icon(Icons.auto_awesome_rounded),
                    label: const Text('محاسبه طالع ازدواج و تفاهم'),
                  ),
                ],
              ),
            ),
          ),
          if (_calculated) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF361432), Color(0xFF162044)],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppTheme.royalGold.withOpacity(0.5)),
              ),
              child: Column(
                children: [
                  Text(
                    '${profile.displayName}  💞  $partnerDisplay',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '٪${JalaliDate.toPersianDigits('${res['total']}')}',
                    style: const TextStyle(
                      fontSize: 44,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.brightGold,
                    ),
                  ),
                  Text(
                    res['verdict'] as String,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.pinkAccent,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _scoreBar('تفاهم عاطفی و مهر قلبی', res['emotional'] as int),
                  const SizedBox(height: 8),
                  _scoreBar('هم‌فکری و گفت‌وگو', res['intellectual'] as int),
                  const SizedBox(height: 8),
                  _scoreBar('ثبات و دوام زندگی مشترک', res['stability'] as int),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'تحلیل ستاره‌شناسی پیوند شما',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      res['analysis'] as String,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.8,
                        color: isDark ? Colors.white.withOpacity(0.9) : Colors.black87,
                      ),
                    ),
                    const Divider(height: 24),
                    const Row(
                      children: [
                        Icon(Icons.vpn_key_rounded, color: AppTheme.royalGold, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'کلید طلایی خوشبختی این رابطه',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      res['goldenKey'] as String,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.75,
                        color: isDark ? Colors.white.withOpacity(0.9) : Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _scoreBar(String title, int score) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
            Text(
              '٪${JalaliDate.toPersianDigits('$score')}',
              style: const TextStyle(color: AppTheme.brightGold, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: score / 100.0,
            minHeight: 7,
            backgroundColor: Colors.white12,
            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.royalGold),
          ),
        ),
      ],
    );
  }
}
