import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../data/birth_fortunes_data.dart';
import '../data/divination_data.dart';
import '../services/app_state_provider.dart';
import '../theme/app_theme.dart';
import '../utils/astronomy_engine.dart';
import '../utils/jalali_date.dart';
import 'cosmic_almanac_screen.dart';

/// صفحه فال روزانه بر اساس تاریخ امروز و ماه تولد کاربر
class DailyFortuneScreen extends StatelessWidget {
  const DailyFortuneScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<AppStateProvider>().profile!;
    final today = JalaliDate.now();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mData = BirthFortunesRepository.getMonthData(profile.birthMonth);

    // انتخاب قطعی (Deterministic) برای هر روز خاص و ماه تولد کاربر
    final seed = today.year * 400 + today.month * 32 + today.day + profile.birthMonth * 7 + profile.birthDay;
    final msg = DivinationRepository.dailyMessages[seed % DivinationRepository.dailyMessages.length];
    final moon = AstronomyEngine.getMoonPhase();
    final lunar = AstronomyEngine.getLunarZodiacStatus();
    final hours = AstronomyEngine.getTodayPlanetaryHours();
    final currentHour = hours.firstWhere((h) => h.isCurrentHour, orElse: () => hours.first);
    final bestSaeed = hours.firstWhere((h) => h.qualityTier == 2, orElse: () => currentHour);
    final luckyHour = '${bestSaeed.timeRangeLabel} (${bestSaeed.planetPersian} — ${bestSaeed.fortuneLevel})';

    return Scaffold(
      appBar: AppBar(title: const Text('طالع روزانه اختصاصی شما')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF172B4D), Color(0xFF0E443E)],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppTheme.royalGold.withOpacity(0.5)),
            ),
            child: Column(
              children: [
                Text(
                  today.formatWithWeekDay(),
                  style: const TextStyle(color: Colors.white70, fontSize: 13.5),
                ),
                const SizedBox(height: 8),
                Text(
                  msg['title']!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.brightGold,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'سطح ارتعاش مثبت امروز برای متولد ${mData.monthName}: ${msg['energy']}',
                    style: const TextStyle(
                      color: AppTheme.turquoiseGlow,
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.wb_twilight_rounded, color: AppTheme.royalGold),
                      SizedBox(width: 8),
                      Text(
                        'پیام امروز ستارگان',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    msg['message']!,
                    style: TextStyle(
                      fontSize: 14.5,
                      height: 1.85,
                      color: isDark ? Colors.white.withOpacity(0.92) : Colors.black87,
                    ),
                  ),
                  const Divider(height: 24),
                  _bulletRow(context, Icons.check_circle_outline_rounded, Colors.green, 'کارهای مناسب امروز:', msg['do']!),
                  const SizedBox(height: 12),
                  _bulletRow(context, Icons.info_outline_rounded, Colors.orange, 'پرهیز امروز:', msg['avoid']!),
                  const SizedBox(height: 12),
                  _bulletRow(context, Icons.schedule_rounded, AppTheme.turquoiseGlow, 'بهترین ساعت سعد کوکبی امروز:', luckyHour),
                  const SizedBox(height: 12),
                  _bulletRow(
                    context,
                    Icons.nightlight_round,
                    AppTheme.royalGold,
                    'وضعیت ماه در آسمان امروز:',
                    '${moon.emoji} ${moon.phaseName} در برج ${lunar.signName} (${lunar.statusTitle})',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CosmicAlmanacScreen()),
            ),
            icon: const Icon(Icons.auto_graph_rounded),
            label: const Text('مشاهده جدول ۲۴ ساعته کوکبی، قمر در عقرب و بیوریتم'),
          ),
        ],
      ),
    );
  }

  Widget _bulletRow(BuildContext context, IconData icon, Color color, String label, String text) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 13.5, height: 1.7, color: textColor),
              children: [
                TextSpan(
                  text: '$label ',
                  style: TextStyle(fontWeight: FontWeight.w700, color: color),
                ),
                TextSpan(text: text),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// صفحه فال قهوه سنتی (سه نشان در لبه، دیواره و کف فنجان)
class CoffeeFortuneScreen extends StatefulWidget {
  const CoffeeFortuneScreen({super.key});

  @override
  State<CoffeeFortuneScreen> createState() => _CoffeeFortuneScreenState();
}

class _CoffeeFortuneScreenState extends State<CoffeeFortuneScreen> {
  List<CoffeeSymbol>? _drawnSymbols;
  bool _brewing = false;

  Future<void> _readCup() async {
    HapticFeedback.mediumImpact();
    setState(() => _brewing = true);
    await Future.delayed(const Duration(milliseconds: 1000));
    final list = List<CoffeeSymbol>.from(DivinationRepository.coffeeSymbols)..shuffle(Random());
    if (!mounted) return;
    setState(() {
      _drawnSymbols = list.take(3).toList();
      _brewing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('فال قهوه و نقش‌خوانی فنجان')),
      body: _drawnSymbols == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF2B1B12),
                        border: Border.all(color: AppTheme.royalGold, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.royalGold.withOpacity(0.25),
                            blurRadius: 28,
                          ),
                        ],
                      ),
                      child: Center(
                        child: _brewing
                            ? const CircularProgressIndicator(color: AppTheme.brightGold)
                            : const Text('☕', style: TextStyle(fontSize: 64)),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'نیت کنید و فنجان را برگردانید',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.brightGold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'در سنت کهن فال قهوه، نقش‌های «لبه فنجان» از آینده نزدیک، «دیواره فنجان» از مسیر پیش‌رو و «کف فنجان» از ریشه و بنیان نیت شما خبر می‌دهند.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, height: 1.8),
                    ),
                    const SizedBox(height: 26),
                    ElevatedButton.icon(
                      onPressed: _brewing ? null : _readCup,
                      icon: const Icon(Icons.coffee_rounded),
                      label: const Text('برگرداندن فنجان و مشاهده نقش‌ها'),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text(
                    'سه نشان آشکارشده در فنجان شما:',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.brightGold,
                    ),
                  ),
                ),
                ..._drawnSymbols!.map(
                  (sym) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(sym.icon, style: const TextStyle(fontSize: 34)),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'نشان «${sym.name}»',
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                                      ),
                                      Text(
                                        sym.zone,
                                        style: const TextStyle(fontSize: 12, color: AppTheme.royalGold),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(sym.meaning, style: const TextStyle(fontSize: 14, height: 1.75)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: () => setState(() => _drawnSymbols = null),
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('گرفتن فال قهوه جدید'),
                ),
              ],
            ),
    );
  }
}

/// صفحه تاروت کبیر سه کارتی (گذشته، حال، آینده)
class TarotScreen extends StatefulWidget {
  const TarotScreen({super.key});

  @override
  State<TarotScreen> createState() => _TarotScreenState();
}

class _TarotScreenState extends State<TarotScreen> {
  List<TarotCardData>? _spread;

  void _drawThreeCards() {
    HapticFeedback.selectionClick();
    final deck = List<TarotCardData>.from(DivinationRepository.majorArcana)..shuffle(Random());
    setState(() {
      _spread = deck.take(3).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    const positions = [
      'کارت اول: ریشه و گذشته نیت',
      'کارت دوم: وضعیت کنونی و انرژی حال',
      'کارت سوم: چشم‌انداز آینده و نتیجه',
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('فال تاروت کبیر (چیدمان سه‌گانه)')),
      body: _spread == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        3,
                        (i) => Container(
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          width: 82,
                          height: 130,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF1F1638), Color(0xFF0E2938)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppTheme.royalGold, width: 1.5),
                          ),
                          child: const Center(
                            child: Icon(Icons.auto_awesome, color: AppTheme.brightGold, size: 30),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 26),
                    const Text(
                      'چیدمان کلاسیک گذشته • حال • آینده',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.brightGold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'بر موضوع مورد نظر خود تمرکز کنید تا سه کارت از مجموعه آرکانای کبیر برای روشن ساختن ابعاد پنهان مسیرتان برگزیده شوند.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, height: 1.8),
                    ),
                    const SizedBox(height: 26),
                    ElevatedButton.icon(
                      onPressed: _drawThreeCards,
                      icon: const Icon(Icons.style_rounded),
                      label: const Text('انتخاب و رو کردن ۳ کارت'),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ...List.generate(3, (idx) {
                  final card = _spread![idx];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              positions[idx],
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.turquoiseGlow,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Text(card.symbol, style: const TextStyle(fontSize: 36)),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${card.persianTitle} (${card.englishTitle})',
                                        style: const TextStyle(
                                          fontSize: 16.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.brightGold,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        card.keywords,
                                        style: const TextStyle(fontSize: 12, color: Colors.white60),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(card.lightMeaning, style: const TextStyle(fontSize: 14, height: 1.75)),
                            const Divider(height: 20),
                            Text(
                              '💡 رهنمود: ${card.actionAdvice}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.royalGold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                ElevatedButton.icon(
                  onPressed: _drawThreeCards,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('بر زدن دوباره کارت‌ها'),
                ),
                const SizedBox(height: 20),
              ],
            ),
    );
  }
}
