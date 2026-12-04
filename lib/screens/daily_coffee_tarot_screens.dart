import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../data/birth_fortunes_data.dart';
import '../data/divination_data.dart';
import '../models/user_model.dart';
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

    final seed = today.year * 400 +
        today.month * 32 +
        today.day +
        profile.birthMonth * 7 +
        profile.birthDay;
    final msg = DivinationRepository
        .dailyMessages[seed % DivinationRepository.dailyMessages.length];
    final moon = AstronomyEngine.getMoonPhase();
    final lunar = AstronomyEngine.getLunarZodiacStatus();
    final hours = AstronomyEngine.getTodayPlanetaryHours();
    final currentHour =
        hours.firstWhere((h) => h.isCurrentHour, orElse: () => hours.first);
    final bestSaeed =
        hours.firstWhere((h) => h.qualityTier == 2, orElse: () => currentHour);
    final luckyHour =
        '${bestSaeed.timeRangeLabel} (${bestSaeed.planetPersian} — ${bestSaeed.fortuneLevel})';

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
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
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
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    msg['message']!,
                    style: TextStyle(
                      fontSize: 14.5,
                      height: 1.85,
                      color: isDark
                          ? Colors.white.withOpacity(0.92)
                          : Colors.black87,
                    ),
                  ),
                  const Divider(height: 24),
                  _bulletRow(context, Icons.check_circle_outline_rounded,
                      Colors.green, 'کارهای مناسب امروز:', msg['do']!),
                  const SizedBox(height: 12),
                  _bulletRow(context, Icons.info_outline_rounded, Colors.orange,
                      'پرهیز امروز:', msg['avoid']!),
                  const SizedBox(height: 12),
                  _bulletRow(
                      context,
                      Icons.schedule_rounded,
                      AppTheme.turquoiseGlow,
                      'بهترین ساعت سعد کوکبی امروز:',
                      luckyHour),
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
            label:
                const Text('مشاهده جدول ۲۴ ساعته کوکبی، قمر در عقرب و بیوریتم'),
          ),
        ],
      ),
    );
  }

  Widget _bulletRow(BuildContext context, IconData icon, Color color,
      String label, String text) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: TextStyle(
                  fontFamily: 'Vazirmatn',
                  fontSize: 13.5,
                  height: 1.7,
                  color: textColor),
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

/// ============================================================================
/// صفحه فال قهوه سنتی (با تصویرسازی واقعی نقش‌های داخل فنجان و ورود به تعبیر)
/// ============================================================================
enum _CoffeeStage { ready, flipping, cupVision, reading }

class CoffeeFortuneScreen extends StatefulWidget {
  const CoffeeFortuneScreen({super.key});

  @override
  State<CoffeeFortuneScreen> createState() => _CoffeeFortuneScreenState();
}

class _CoffeeFortuneScreenState extends State<CoffeeFortuneScreen>
    with SingleTickerProviderStateMixin {
  _CoffeeStage _stage = _CoffeeStage.ready;
  List<CoffeeSymbol> _drawnSymbols = [];
  int _selectedZoneIdx = 0; // 0: لبه، 1: دیواره، 2: کف
  late final AnimationController _revealController;

  @override
  void initState() {
    super.initState();
    _revealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
  }

  @override
  void dispose() {
    _revealController.dispose();
    super.dispose();
  }

  Future<void> _flipCupAndDraw() async {
    HapticFeedback.mediumImpact();
    setState(() => _stage = _CoffeeStage.flipping);

    final rng = Random();
    final rimPool = DivinationRepository.coffeeSymbols
        .where((s) => s.zoneLevel == 0)
        .toList()
      ..shuffle(rng);
    final wallPool = DivinationRepository.coffeeSymbols
        .where((s) => s.zoneLevel == 1)
        .toList()
      ..shuffle(rng);
    final basePool = DivinationRepository.coffeeSymbols
        .where((s) => s.zoneLevel == 2)
        .toList()
      ..shuffle(rng);

    await Future.delayed(const Duration(milliseconds: 1150));
    if (!mounted) return;
    HapticFeedback.lightImpact();
    setState(() {
      _drawnSymbols = [rimPool.first, wallPool.first, basePool.first];
      _selectedZoneIdx = 0;
      _stage = _CoffeeStage.cupVision;
    });
    _revealController.forward(from: 0);
  }

  void _resetCoffee() {
    HapticFeedback.selectionClick();
    setState(() {
      _stage = _CoffeeStage.ready;
      _drawnSymbols = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final appState = context.watch<AppStateProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _stage == _CoffeeStage.reading
              ? 'تعبیر کامل نقش‌های فنجان'
              : 'فال قهوه و نقش‌خوانی فنجان',
        ),
        actions: [
          if (_stage == _CoffeeStage.reading && _drawnSymbols.length == 3)
            IconButton(
              tooltip: 'ذخیره در نشان‌شده‌ها',
              icon: Icon(
                appState.isFortuneSaved(
                        'coffee_${_drawnSymbols.map((e) => e.shapeKey).join('_')}')
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
              ),
              onPressed: () {
                final id =
                    'coffee_${_drawnSymbols.map((e) => e.shapeKey).join('_')}';
                appState.toggleSaveFortune(
                  SavedFortuneItem(
                    id: id,
                    categoryTitle: 'فال قهوه',
                    title:
                        'نقش‌های ${_drawnSymbols[0].name} • ${_drawnSymbols[1].name} • ${_drawnSymbols[2].name}',
                    subtitle: 'لبه، دیواره و کف فنجان',
                    content: _drawnSymbols
                        .map((s) => '☕ ${s.zone} — ${s.name}:\n${s.meaning}')
                        .join('\n\n'),
                    advice: 'نیت قلبی خود را با آرامش و گام‌های استوار دنبال کنید.',
                    createdAtJalali: JalaliDate.now().formatFull(),
                  ),
                );
              },
            ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 380),
        child: _buildBodyByStage(context, isDark),
      ),
    );
  }

  Widget _buildBodyByStage(BuildContext context, bool isDark) {
    switch (_stage) {
      case _CoffeeStage.ready:
      case _CoffeeStage.flipping:
        return _buildReadyAndFlippingView(isDark);
      case _CoffeeStage.cupVision:
        return _buildCupVisionView(isDark);
      case _CoffeeStage.reading:
        return _buildFullInterpretationView(isDark);
    }
  }

  Widget _buildReadyAndFlippingView(bool isDark) {
    final isFlipping = _stage == _CoffeeStage.flipping;
    return Center(
      key: const ValueKey('coffee_ready'),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: isFlipping ? pi : 0),
              duration: const Duration(milliseconds: 950),
              curve: Curves.easeInOutBack,
              builder: (context, angle, child) {
                return Transform.rotate(
                  angle: angle * 0.15,
                  child: Transform.scale(
                    scale: isFlipping ? 1.06 : 1.0,
                    child: child,
                  ),
                );
              },
              child: Container(
                width: 176,
                height: 176,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(
                    colors: [Color(0xFF4A2E1B), Color(0xFF1E110A)],
                  ),
                  border: Border.all(color: AppTheme.royalGold, width: 2.2),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.royalGold.withOpacity(0.28),
                      blurRadius: 32,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Center(
                  child: isFlipping
                      ? const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(
                              color: AppTheme.brightGold,
                              strokeWidth: 3,
                            ),
                            SizedBox(height: 12),
                            Text(
                              'در حال نشستن نقش‌ها...',
                              style: TextStyle(
                                color: AppTheme.brightGold,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        )
                      : const Text('☕', style: TextStyle(fontSize: 70)),
                ),
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'نیت کنید و فنجان را برگردانید',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w700,
                color: AppTheme.brightGold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'پس از برگرداندن فنجان، ابتدا تصویر واقعی رسوب قهوه و ۳ نقش پدیدار شده در «لبه»، «دیواره» و «کف فنجان» برایتان ترسیم می‌شود و سپس وارد رمزگشایی و تعبیر کامل فال می‌شوید.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.85,
                color: isDark ? Colors.white70 : Colors.black87,
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: isFlipping ? null : _flipCupAndDraw,
                icon: const Icon(Icons.coffee_rounded),
                label: const Text('برگرداندن فنجان و مشاهده نقش‌ها'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCupVisionView(bool isDark) {
    const zoneShortLabels = ['لبه فنجان', 'دیواره میانی', 'کف فنجان'];
    final activeSym = _drawnSymbols[_selectedZoneIdx];

    return ListView(
      key: const ValueKey('coffee_vision'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        const Text(
          'نقش‌های پدیدار شده در فنجان شما',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppTheme.brightGold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'روی هر بخش از فنجان یا دکمه‌های زیر بزنید تا مکان دقیق هر نقش را داخل فنجان ببینید',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12.5,
            color: isDark ? Colors.white70 : Colors.black54,
          ),
        ),
        const SizedBox(height: 16),

        // نمای گرافیکی از بالا به داخل فنجان چینی و رسوب قهوه
        Center(
          child: AnimatedBuilder(
            animation: _revealController,
            builder: (context, _) {
              return GestureDetector(
                onTapUp: (details) {
                  // تشخیص ناحیه لمس در دایره فنجان (مرکز = کف، میانه = دیواره، بیرون = لبه)
                  const radius = 145.0;
                  final dx = details.localPosition.dx - radius;
                  final dy = details.localPosition.dy - radius;
                  final dist = sqrt(dx * dx + dy * dy);
                  HapticFeedback.selectionClick();
                  setState(() {
                    if (dist < 52) {
                      _selectedZoneIdx = 2;
                    } else if (dist < 98) {
                      _selectedZoneIdx = 1;
                    } else {
                      _selectedZoneIdx = 0;
                    }
                  });
                },
                child: SizedBox(
                  width: 290,
                  height: 290,
                  child: CustomPaint(
                    painter: _CoffeeCupInsidePainter(
                      symbols: _drawnSymbols,
                      selectedZone: _selectedZoneIdx,
                      revealProgress: Curves.easeOutCubic
                          .transform(_revealController.value),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),

        // انتخابگر ۳ لایه فنجان
        Row(
          children: List.generate(3, (idx) {
            final sym = _drawnSymbols[idx];
            final isSelected = _selectedZoneIdx == idx;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(left: idx < 2 ? 8 : 0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedZoneIdx = idx);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: const EdgeInsets.symmetric(
                        vertical: 10, horizontal: 6),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.royalGold.withOpacity(0.22)
                          : (isDark ? const Color(0xFF131C33) : Colors.white),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected
                            ? AppTheme.brightGold
                            : AppTheme.royalGold.withOpacity(0.25),
                        width: isSelected ? 1.6 : 1.0,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(sym.icon, style: const TextStyle(fontSize: 22)),
                        const SizedBox(height: 4),
                        Text(
                          zoneShortLabels[idx],
                          style: TextStyle(
                            fontSize: 11,
                            color: isSelected
                                ? AppTheme.brightGold
                                : (isDark ? Colors.white60 : Colors.black54),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          sym.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 14),

        // پیش‌نمایش نقش انتخاب‌شده
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF281911), Color(0xFF161F36)],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.royalGold.withOpacity(0.45)),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppTheme.royalGold.withOpacity(0.16),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(activeSym.icon,
                      style: const TextStyle(fontSize: 28)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'نقشِ «${activeSym.name}» پدیدار شد',
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.brightGold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'جایگاه در فنجان: ${activeSym.zone}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // دکمه اصلی ورود به تعبیر فال قهوه
        ElevatedButton.icon(
          onPressed: () {
            HapticFeedback.mediumImpact();
            setState(() => _stage = _CoffeeStage.reading);
          },
          icon: const Icon(Icons.auto_stories_rounded),
          label: const Text('ورود به تعبیر کامل فال قهوه'),
        ),
        const SizedBox(height: 10),
        TextButton.icon(
          onPressed: _resetCoffee,
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: const Text('نیت مجدد و برگرداندن فنجان تازه'),
        ),
      ],
    );
  }

  Widget _buildFullInterpretationView(bool isDark) {
    return ListView(
      key: const ValueKey('coffee_reading'),
      padding: const EdgeInsets.all(16),
      children: [
        // نوار خلاصه فنجان در بالای تعبیر با امکان بازگشت به نمای تصویر فنجان
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF2B1B12), Color(0xFF142038)],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.royalGold.withOpacity(0.45)),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 58,
                height: 58,
                child: CustomPaint(
                  painter: _CoffeeCupInsidePainter(
                    symbols: _drawnSymbols,
                    selectedZone: -1,
                    revealProgress: 1.0,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'رمزگشایی سه لایه فنجان شما',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.brightGold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _drawnSymbols.map((e) => e.name).join(' • '),
                      style: const TextStyle(
                          fontSize: 12, color: Colors.white70),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => setState(() => _stage = _CoffeeStage.cupVision),
                child: const Text('نمای فنجان'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        ..._drawnSymbols.map(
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
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: const Color(0xFF3A2416),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color: AppTheme.royalGold.withOpacity(0.45)),
                          ),
                          child: CustomPaint(
                            painter: _SingleCoffeeShapePainter(sym.shapeKey),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'نشان «${sym.name}» ${sym.icon}',
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                sym.zone,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.royalGold,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      sym.meaning,
                      style: const TextStyle(fontSize: 14, height: 1.8),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // جمع‌بندی نهایی فال قهوه
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF132435) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.turquoiseGlow.withOpacity(0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.auto_awesome_rounded,
                      color: AppTheme.turquoiseGlow, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'پیوند نهایی نقش‌های فنجان',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'در فنجان شما، بنیان نیت با نشان «${_drawnSymbols[2].name}» در کف فنجان استوار شده، مسیر حرکت با «${_drawnSymbols[1].name}» هموار می‌گردد و در آینده نزدیک مژده «${_drawnSymbols[0].name}» بر لبه فنجان نشسته است. با آرامش خاطر و توکل پیش بروید.',
                style: const TextStyle(fontSize: 13.5, height: 1.8),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: _resetCoffee,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('گرفتن فال قهوه جدید'),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

/// نقاش حرفه‌ای داخل فنجان قهوه چینی، نعلبکی، بافت رسوب قهوه و ۳ نقش پدیدار شده
class _CoffeeCupInsidePainter extends CustomPainter {
  final List<CoffeeSymbol> symbols;
  final int selectedZone; // 0: لبه, 1: دیواره, 2: کف, -1: بدون هایلایت
  final double revealProgress;

  _CoffeeCupInsidePainter({
    required this.symbols,
    required this.selectedZone,
    required this.revealProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;

    // ۱. سایه بیرونی و نعلبکی چینی طلایی‌کرم
    final saucerPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFF5EFE6), Color(0xFFDCCBB4), Color(0xFFB39977)],
        stops: [0.65, 0.9, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: r));
    canvas.drawCircle(center, r * 0.98, saucerPaint);

    final goldRim = Paint()
      ..color = const Color(0xFFD4AF37)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.025;
    canvas.drawCircle(center, r * 0.96, goldRim);

    // دسته ظریف فنجان در سمت راست
    final handlePath = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(center.dx + r * 0.84, center.dy),
            width: r * 0.24,
            height: r * 0.14,
          ),
          Radius.circular(r * 0.06),
        ),
      );
    canvas.drawPath(
      handlePath,
      Paint()..color = const Color(0xFFEAE0D0),
    );
    canvas.drawPath(handlePath, goldRim..strokeWidth = r * 0.018);

    // ۲. دهانه فنجان چینی (لایه درونی روشن‌تر با شیب قهوه)
    final cupRadius = r * 0.80;
    final cupInteriorPaint = Paint()
      ..shader = const RadialGradient(
        colors: [
          Color(0xFF2B170C), // کف فنجان تیره و غلیظ
          Color(0xFF4E2D18), // دیواره میانی قهوه
          Color(0xFF9C724F), // لبه رسوب‌گرفته
          Color(0xFFF3ECE1), // لبه چینی سفید-کرم
        ],
        stops: [0.0, 0.42, 0.78, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: cupRadius));
    canvas.drawCircle(center, cupRadius, cupInteriorPaint);

    // لبه طلایی دهانه فنجان
    canvas.drawCircle(
      center,
      cupRadius,
      Paint()
        ..color = const Color(0xFFD4AF37)
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.028,
    );

    // ۳. بافت طبیعی رگه‌ها و ذرات قهوه در فنجان
    final speckPaint = Paint()
      ..color = const Color(0xFF1E0E06).withOpacity(0.35 * revealProgress)
      ..style = PaintingStyle.fill;
    final seeded = Random(42);
    for (int i = 0; i < 65; i++) {
      final ang = seeded.nextDouble() * 2 * pi;
      final dist = cupRadius * (0.12 + seeded.nextDouble() * 0.74);
      final pt = Offset(center.dx + cos(ang) * dist, center.dy + sin(ang) * dist);
      canvas.drawCircle(pt, r * (0.006 + seeded.nextDouble() * 0.012), speckPaint);
    }

    // خطوط راهنمای ظریف ۳ ناحیه (لبه، دیواره، کف)
    final guidePaint = Paint()
      ..color = const Color(0xFFF5D061).withOpacity(0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, cupRadius * 0.36, guidePaint);
    canvas.drawCircle(center, cupRadius * 0.68, guidePaint);

    if (symbols.length < 3) return;

    // مختصات ۳ نقش در داخل فنجان:
    // ۰: لبه فنجان (بالا-راست)، ۱: دیواره میانی (چپ-پایین)، ۲: کف فنجان (مرکز)
    final positions = [
      Offset(center.dx + cupRadius * 0.46, center.dy - cupRadius * 0.56), // لبه
      Offset(center.dx - cupRadius * 0.46, center.dy + cupRadius * 0.22), // دیواره
      center, // کف فنجان
    ];
    final shapeSizes = [cupRadius * 0.30, cupRadius * 0.32, cupRadius * 0.34];

    for (int i = 0; i < 3; i++) {
      final pos = positions[i];
      final boxSize = shapeSizes[i] * revealProgress;
      final isSel = selectedZone == i;

      if (isSel) {
        // هاله نورانی دور نقش انتخاب‌شده در فنجان
        canvas.drawCircle(
          pos,
          boxSize * 0.78,
          Paint()
            ..color = const Color(0xFFF5D061).withOpacity(0.24)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
        );
        canvas.drawCircle(
          pos,
          boxSize * 0.72,
          Paint()
            ..color = const Color(0xFFF5D061).withOpacity(0.85)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
      }

      // رسم خود نقش با جوهر روشن رسوب قهوه و سایه قهوه غلیظ
      _CoffeeMotifDrawer.drawMotif(
        canvas,
        symbols[i].shapeKey,
        pos,
        boxSize,
        isHighlighted: isSel || selectedZone == -1,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CoffeeCupInsidePainter oldDelegate) {
    return oldDelegate.selectedZone != selectedZone ||
        oldDelegate.revealProgress != revealProgress ||
        oldDelegate.symbols != symbols;
  }
}

class _SingleCoffeeShapePainter extends CustomPainter {
  final String shapeKey;
  _SingleCoffeeShapePainter(this.shapeKey);

  @override
  void paint(Canvas canvas, Size size) {
    _CoffeeMotifDrawer.drawMotif(
      canvas,
      shapeKey,
      Offset(size.width / 2, size.height / 2),
      size.width * 0.68,
      isHighlighted: true,
    );
  }

  @override
  bool shouldRepaint(covariant _SingleCoffeeShapePainter oldDelegate) =>
      oldDelegate.shapeKey != shapeKey;
}

/// موتور رسم برداری ۱۲ نقش اصیل فال قهوه (شبیه طرح‌های واقعی تشکیل‌شده در رسوب فنجان)
class _CoffeeMotifDrawer {
  static void drawMotif(
    Canvas canvas,
    String key,
    Offset c,
    double s, {
    bool isHighlighted = false,
  }) {
    if (s <= 1) return;
    final r = s * 0.5;
    final shadowPaint = Paint()
      ..color = const Color(0xFF1A0D05).withOpacity(0.85)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = max(2.2, s * 0.11);

    final creamFoamPaint = Paint()
      ..color = isHighlighted
          ? const Color(0xFFFCE8B2)
          : const Color(0xFFE6CBA5).withOpacity(0.88)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = max(1.6, s * 0.075);

    final path = Path();
    switch (key) {
      case 'bird':
        // پرنده با بال‌های گشوده در رسوب قهوه
        path.moveTo(c.dx - r * 0.85, c.dy - r * 0.15);
        path.quadraticBezierTo(c.dx - r * 0.35, c.dy - r * 0.85, c.dx, c.dy - r * 0.05);
        path.quadraticBezierTo(c.dx + r * 0.35, c.dy - r * 0.85, c.dx + r * 0.85, c.dy - r * 0.15);
        path.moveTo(c.dx - r * 0.2, c.dy + r * 0.1);
        path.quadraticBezierTo(c.dx, c.dy + r * 0.55, c.dx + r * 0.25, c.dy + r * 0.35);
        break;
      case 'key':
        // کلید سنتی
        path.addOval(Rect.fromCircle(center: Offset(c.dx - r * 0.42, c.dy), radius: r * 0.34));
        path.moveTo(c.dx - r * 0.08, c.dy);
        path.lineTo(c.dx + r * 0.82, c.dy);
        path.moveTo(c.dx + r * 0.52, c.dy);
        path.lineTo(c.dx + r * 0.52, c.dy + r * 0.36);
        path.moveTo(c.dx + r * 0.78, c.dy);
        path.lineTo(c.dx + r * 0.78, c.dy + r * 0.36);
        break;
      case 'tree':
        // درخت ریشه‌دار و شاخه‌گستر
        path.moveTo(c.dx, c.dy + r * 0.75);
        path.lineTo(c.dx, c.dy - r * 0.25);
        path.moveTo(c.dx - r * 0.45, c.dy + r * 0.82);
        path.quadraticBezierTo(c.dx, c.dy + r * 0.55, c.dx + r * 0.45, c.dy + r * 0.82);
        path.addOval(Rect.fromCircle(center: Offset(c.dx, c.dy - r * 0.38), radius: r * 0.46));
        break;
      case 'ring':
        // حلقه و نگین درخشان بالا
        path.addOval(Rect.fromCircle(center: Offset(c.dx, c.dy + r * 0.16), radius: r * 0.52));
        path.moveTo(c.dx, c.dy - r * 0.36);
        path.lineTo(c.dx - r * 0.28, c.dy - r * 0.68);
        path.lineTo(c.dx, c.dy - r * 0.88);
        path.lineTo(c.dx + r * 0.28, c.dy - r * 0.68);
        path.close();
        break;
      case 'horse':
        // نیم‌رخ سر و یال اسب و حرکت تند
        path.moveTo(c.dx - r * 0.55, c.dy + r * 0.65);
        path.quadraticBezierTo(c.dx - r * 0.45, c.dy - r * 0.25, c.dx - r * 0.05, c.dy - r * 0.72);
        path.lineTo(c.dx + r * 0.15, c.dy - r * 0.88);
        path.lineTo(c.dx + r * 0.65, c.dy - r * 0.32);
        path.quadraticBezierTo(c.dx + r * 0.35, c.dy + r * 0.05, c.dx + r * 0.2, c.dy + r * 0.65);
        break;
      case 'star':
        // ستاره هشت‌پر بخت
        for (int i = 0; i < 8; i++) {
          final a = i * pi / 4;
          path.moveTo(c.dx, c.dy);
          path.lineTo(c.dx + cos(a) * r * 0.82, c.dy + sin(a) * r * 0.82);
        }
        break;
      case 'fish':
        // ماهی زلال
        path.moveTo(c.dx - r * 0.75, c.dy);
        path.quadraticBezierTo(c.dx - r * 0.1, c.dy - r * 0.68, c.dx + r * 0.55, c.dy + r * 0.35);
        path.moveTo(c.dx - r * 0.75, c.dy);
        path.quadraticBezierTo(c.dx - r * 0.1, c.dy + r * 0.68, c.dx + r * 0.55, c.dy - r * 0.35);
        path.moveTo(c.dx + r * 0.55, c.dy - r * 0.35);
        path.lineTo(c.dx + r * 0.82, c.dy);
        path.lineTo(c.dx + r * 0.55, c.dy + r * 0.35);
        break;
      case 'road':
        // جاده پیچان رو به قله
        path.moveTo(c.dx - r * 0.55, c.dy + r * 0.82);
        path.cubicTo(
          c.dx + r * 0.35, c.dy + r * 0.25,
          c.dx - r * 0.45, c.dy - r * 0.25,
          c.dx + r * 0.15, c.dy - r * 0.82,
        );
        path.moveTo(c.dx + r * 0.05, c.dy + r * 0.82);
        path.cubicTo(
          c.dx + r * 0.75, c.dy + r * 0.25,
          c.dx - r * 0.05, c.dy - r * 0.25,
          c.dx + r * 0.42, c.dy - r * 0.82,
        );
        break;
      case 'crown':
        // تاج خورشیدی
        path.moveTo(c.dx - r * 0.75, c.dy + r * 0.45);
        path.lineTo(c.dx - r * 0.65, c.dy - r * 0.45);
        path.lineTo(c.dx - r * 0.22, c.dy + r * 0.05);
        path.lineTo(c.dx, c.dy - r * 0.68);
        path.lineTo(c.dx + r * 0.22, c.dy + r * 0.05);
        path.lineTo(c.dx + r * 0.65, c.dy - r * 0.45);
        path.lineTo(c.dx + r * 0.75, c.dy + r * 0.45);
        path.close();
        break;
      case 'butterfly':
        // پروانه چهاربال
        path.moveTo(c.dx, c.dy - r * 0.75);
        path.lineTo(c.dx, c.dy + r * 0.75);
        path.addOval(Rect.fromCenter(
            center: Offset(c.dx - r * 0.42, c.dy - r * 0.25),
            width: r * 0.72,
            height: r * 0.55));
        path.addOval(Rect.fromCenter(
            center: Offset(c.dx + r * 0.42, c.dy - r * 0.25),
            width: r * 0.72,
            height: r * 0.55));
        path.addOval(Rect.fromCenter(
            center: Offset(c.dx - r * 0.34, c.dy + r * 0.34),
            width: r * 0.55,
            height: r * 0.45));
        path.addOval(Rect.fromCenter(
            center: Offset(c.dx + r * 0.34, c.dy + r * 0.34),
            width: r * 0.55,
            height: r * 0.45));
        break;
      case 'boat':
        // قایق بادبانی آرام بر موج
        path.moveTo(c.dx - r * 0.78, c.dy + r * 0.25);
        path.quadraticBezierTo(c.dx, c.dy + r * 0.78, c.dx + r * 0.78, c.dy + r * 0.25);
        path.close();
        path.moveTo(c.dx, c.dy + r * 0.22);
        path.lineTo(c.dx, c.dy - r * 0.78);
        path.lineTo(c.dx + r * 0.58, c.dy + r * 0.08);
        path.close();
        break;
      default:
        // شمع فروزان
        path.addRRect(RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: Offset(c.dx, c.dy + r * 0.28),
              width: r * 0.46,
              height: r * 0.88),
          Radius.circular(r * 0.1),
        ));
        path.moveTo(c.dx, c.dy - r * 0.22);
        path.quadraticBezierTo(
            c.dx - r * 0.32, c.dy - r * 0.55, c.dx, c.dy - r * 0.86);
        path.quadraticBezierTo(
            c.dx + r * 0.32, c.dy - r * 0.55, c.dx, c.dy - r * 0.22);
        break;
    }

    canvas.drawPath(path.shift(const Offset(1.5, 1.5)), shadowPaint);
    canvas.drawPath(path, creamFoamPaint);
  }
}

/// ============================================================================
/// صفحه تاروت کبیر سه کارتی (نمایش اکشن، سه‌بعدی و گرافیکی ۳ کارت + ورود به تعبیر)
/// ============================================================================
class TarotScreen extends StatefulWidget {
  const TarotScreen({super.key});

  @override
  State<TarotScreen> createState() => _TarotScreenState();
}

class _TarotScreenState extends State<TarotScreen> {
  List<TarotCardData>? _spread;
  List<bool> _flipped = [false, false, false];
  bool _inInterpretationMode = false;
  bool _isDealing = false;

  static const _shortPos = ['گذشته', 'حال', 'آینده'];
  static const _fullPos = [
    'کارت اول: ریشه و گذشته نیت',
    'کارت دوم: وضعیت کنونی و انرژی حال',
    'کارت سوم: چشم‌انداز آینده و نتیجه',
  ];

  void _prepareNewSpread() {
    HapticFeedback.mediumImpact();
    final deck = List<TarotCardData>.from(DivinationRepository.majorArcana)
      ..shuffle(Random());
    setState(() {
      _spread = deck.take(3).toList();
      _flipped = [false, false, false];
      _inInterpretationMode = false;
      _isDealing = false;
    });
  }

  Future<void> _revealAllSequentially() async {
    if (_isDealing) return;
    if (_spread == null) {
      _prepareNewSpread();
    }
    setState(() => _isDealing = true);
    for (int i = 0; i < 3; i++) {
      if (!mounted) return;
      if (!_flipped[i]) {
        await Future.delayed(Duration(milliseconds: i == 0 ? 140 : 380));
        if (!mounted) return;
        HapticFeedback.selectionClick();
        setState(() => _flipped[i] = true);
      }
    }
    if (mounted) {
      setState(() => _isDealing = false);
    }
  }

  void _flipSingleCard(int index) {
    if (_spread == null) {
      final deck = List<TarotCardData>.from(DivinationRepository.majorArcana)
        ..shuffle(Random());
      setState(() {
        _spread = deck.take(3).toList();
        _flipped = [false, false, false];
        _flipped[index] = true;
      });
      HapticFeedback.mediumImpact();
      return;
    }
    if (!_flipped[index]) {
      HapticFeedback.mediumImpact();
      setState(() => _flipped[index] = true);
    }
  }

  bool get _allThreeRevealed =>
      _spread != null && _flipped.every((element) => element);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final appState = context.watch<AppStateProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _inInterpretationMode
              ? 'تعبیر و رمزگشایی ۳ کارت تاروت'
              : 'فال تاروت کبیر (چیدمان سه‌گانه)',
        ),
        actions: [
          if (_inInterpretationMode && _spread != null)
            IconButton(
              tooltip: 'ذخیره در نشان‌شده‌ها',
              icon: Icon(
                appState.isFortuneSaved(
                        'tarot_${_spread!.map((e) => e.number).join('_')}')
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
              ),
              onPressed: () {
                final id = 'tarot_${_spread!.map((e) => e.number).join('_')}';
                appState.toggleSaveFortune(
                  SavedFortuneItem(
                    id: id,
                    categoryTitle: 'فال تاروت کبیر',
                    title: _spread!.map((e) => e.persianTitle).join(' • '),
                    subtitle: 'چیدمان گذشته، حال و آینده',
                    content: List.generate(
                      3,
                      (i) =>
                          '🃏 ${_fullPos[i]} — ${_spread![i].persianTitle}:\n${_spread![i].lightMeaning}',
                    ).join('\n\n'),
                    advice: _spread![2].actionAdvice,
                    createdAtJalali: JalaliDate.now().formatFull(),
                  ),
                );
              },
            ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 360),
        child: _inInterpretationMode
            ? _buildInterpretationView(isDark)
            : _buildInteractiveTableView(isDark),
      ),
    );
  }

  /// مرحله اول: میز گرافیکی تاروت با چرخش سه‌بعدی کارت‌ها و دکمه ورود به تعبیر
  Widget _buildInteractiveTableView(bool isDark) {
    final revealedCount = _flipped.where((f) => f).length;

    return SingleChildScrollView(
      key: const ValueKey('tarot_table'),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 28),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF151E38).withOpacity(0.9)
                  : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.royalGold.withOpacity(0.32)),
            ),
            child: Row(
              children: [
                const Icon(Icons.auto_awesome_rounded,
                    color: AppTheme.brightGold, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _allThreeRevealed
                        ? 'هر ۳ کارت آرکانای کبیر آشکار شدند! اکنون وارد صفحه تعبیر و رمزگشایی فال شوید.'
                        : (_spread == null
                            ? 'نیت کنید؛ سپس روی تک‌تک کارت‌ها بزنید تا سه‌بعدی برگردند یا دکمه رو کردن یکجا را لمس کنید.'
                            : 'کارت‌های باقی‌مانده را لمس کنید تا برگردند (${JalaliDate.toPersianDigits('$revealedCount')} از ۳ کارت باز شده).'),
                    style: const TextStyle(fontSize: 13, height: 1.65),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // ردیف ۳ کارت بزرگ گرافیکی با انیمیشن چرخش سه‌بعدی (Matrix4 Perspective Flip)
          Row(
            children: List.generate(3, (idx) {
              final isFaceUp = _spread != null && _flipped[idx];
              final cardData = _spread != null ? _spread![idx] : null;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.5),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: isFaceUp
                              ? AppTheme.royalGold.withOpacity(0.22)
                              : Colors.white.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _shortPos[idx],
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isFaceUp
                                ? AppTheme.brightGold
                                : AppTheme.turquoiseGlow,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _Tarot3DFlipCard(
                        isFaceUp: isFaceUp,
                        card: cardData,
                        onTap: () => _flipSingleCard(idx),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 24),

          // خلاصه کوتاه کارت‌های بازشده زیر میز قبل از رفتن به صفحه تعبیر کامل
          if (revealedCount > 0 && _spread != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1A1436), Color(0xFF102A38)],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.royalGold.withOpacity(0.45)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'کارت‌های آشکارشده در چیدمان شما:',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.brightGold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...List.generate(3, (i) {
                    if (!_flipped[i]) return const SizedBox.shrink();
                    final c = _spread![i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Text(c.symbol, style: const TextStyle(fontSize: 18)),
                          const SizedBox(width: 8),
                          Text(
                            '${_shortPos[i]}: ',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppTheme.turquoiseGlow,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              '${c.persianTitle} (${c.keywords})',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],

          // دکمه‌های اکشن پایین میز تاروت
          if (!_allThreeRevealed)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isDealing ? null : _revealAllSequentially,
                icon: const Icon(Icons.style_rounded),
                label: Text(
                  revealedCount == 0
                      ? 'بر زدن و باز کردن سه‌بعدی هر ۳ کارت'
                      : 'رو کردن کارت‌های باقی‌مانده',
                ),
              ),
            )
          else ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  setState(() => _inInterpretationMode = true);
                },
                icon: const Icon(Icons.menu_book_rounded),
                label: const Text('ورود به تعبیر کامل و فال ۳ کارت'),
              ),
            ),
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: _prepareNewSpread,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('بر زدن دوباره دسته تاروت'),
            ),
          ],
        ],
      ),
    );
  }

  /// مرحله دوم: صفحه تعبیر جامع و عمیق ۳ کارت همراه با نمای مینیاتوری کارت‌ها در بالا
  Widget _buildInterpretationView(bool isDark) {
    return ListView(
      key: const ValueKey('tarot_interpretation'),
      padding: const EdgeInsets.all(16),
      children: [
        // هدر مینیاتوری ۳ کارت در بالای صفحه تعبیر با دکمه برگشت به میز کارت‌ها
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1D1438), Color(0xFF102A3A)],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.royalGold.withOpacity(0.45)),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(3, (i) {
                  final c = _spread![i];
                  return Column(
                    children: [
                      Container(
                        width: 66,
                        height: 94,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF281C4D), Color(0xFF122C3D)],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          border:
                              Border.all(color: AppTheme.royalGold, width: 1.2),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              c.romanNumeral,
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppTheme.royalGold,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(c.symbol, style: const TextStyle(fontSize: 26)),
                            const SizedBox(height: 2),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              child: Text(
                                c.persianTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 9.5,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _shortPos[i],
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.turquoiseGlow,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  );
                }),
              ),
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: () => setState(() => _inInterpretationMode = false),
                icon: const Icon(Icons.view_carousel_outlined, size: 18),
                label: const Text('بازگشت به نمای گرافیکی کارت‌ها'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _fullPos[idx],
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.turquoiseGlow,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.royalGold.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'آرکانای ${card.romanNumeral}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.royalGold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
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
                              const SizedBox(height: 3),
                              Text(
                                card.keywords,
                                style: TextStyle(
                                  fontSize: 12,
                                  color:
                                      isDark ? Colors.white60 : Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      card.lightMeaning,
                      style: const TextStyle(fontSize: 14, height: 1.8),
                    ),
                    const Divider(height: 22),
                    Text(
                      '💡 رهنمود عملی: ${card.actionAdvice}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.royalGold,
                        height: 1.7,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),

        ElevatedButton.icon(
          onPressed: _prepareNewSpread,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('نیت جدید و بر زدن دوباره کارت‌ها'),
        ),
        const SizedBox(height: 22),
      ],
    );
  }
}

/// ویجت کارت گرافیکی تاروت با انیمیشن چرخش ۱۸۰ درجه سه‌بعدی واقعی و حاشیه تزئینی اسلیمی-کیهانی
class _Tarot3DFlipCard extends StatelessWidget {
  final bool isFaceUp;
  final TarotCardData? card;
  final VoidCallback onTap;

  const _Tarot3DFlipCard({
    required this.isFaceUp,
    required this.card,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: isFaceUp ? pi : 0),
        duration: const Duration(milliseconds: 680),
        curve: Curves.easeOutBack,
        builder: (context, angle, _) {
          final showFront = angle > (pi / 2);
          final transform = Matrix4.identity()
            ..setEntry(3, 2, 0.0014)
            ..rotateY(angle);

          return Transform(
            alignment: Alignment.center,
            transform: transform,
            child: AspectRatio(
              aspectRatio: 0.60,
              child: showFront && card != null
                  ? Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()..rotateY(pi),
                      child: _buildCardFront(card!),
                    )
                  : _buildCardBack(),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCardBack() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1D133B), Color(0xFF0F263B), Color(0xFF1B1132)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.royalGold, width: 1.8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.38),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: _TarotBackOrnamentPainter()),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.royalGold.withOpacity(0.16),
                    border: Border.all(
                        color: AppTheme.brightGold.withOpacity(0.75), width: 1),
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: AppTheme.brightGold,
                    size: 22,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'لمس کنید',
                  style: TextStyle(
                    fontSize: 10.5,
                    color: AppTheme.brightGold,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardFront(TarotCardData c) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 8),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF28194B), Color(0xFF132D3E), Color(0xFF1A1333)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.brightGold, width: 2.0),
        boxShadow: [
          BoxShadow(
            color: AppTheme.royalGold.withOpacity(0.34),
            blurRadius: 16,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
              color: AppTheme.royalGold.withOpacity(0.45), width: 1.0),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              c.romanNumeral,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: AppTheme.brightGold,
                letterSpacing: 1.2,
              ),
            ),
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.royalGold.withOpacity(0.32),
                    Colors.transparent,
                  ],
                ),
                border: Border.all(
                    color: AppTheme.royalGold.withOpacity(0.4), width: 1),
              ),
              child: Center(
                child: Text(c.symbol, style: const TextStyle(fontSize: 30)),
              ),
            ),
            Column(
              children: [
                Text(
                  c.persianTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  c.englishTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 8.5,
                    color: AppTheme.turquoiseGlow,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TarotBackOrnamentPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xFFD4AF37).withOpacity(0.32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final inner = Rect.fromLTWH(7, 7, size.width - 14, size.height - 14);
    canvas.drawRRect(
        RRect.fromRectAndRadius(inner, const Radius.circular(11)), p);

    final c = Offset(size.width / 2, size.height / 2);
    final r = min(size.width, size.height) * 0.36;
    canvas.drawCircle(c, r, p);
    canvas.drawCircle(c, r * 0.72, p);

    // لوزی هندسی مقدس پشت کارت
    final diamond = Path()
      ..moveTo(c.dx, 14)
      ..lineTo(size.width - 12, c.dy)
      ..lineTo(c.dx, size.height - 14)
      ..lineTo(12, c.dy)
      ..close();
    canvas.drawPath(diamond, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
