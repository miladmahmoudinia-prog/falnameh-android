import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_state_provider.dart';
import '../theme/app_theme.dart';
import '../utils/astronomy_engine.dart';
import '../utils/jalali_date.dart';

class CosmicAlmanacScreen extends StatelessWidget {
  const CosmicAlmanacScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<AppStateProvider>().profile!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();
    final today = JalaliDate.fromDateTime(now);
    final moon = AstronomyEngine.getMoonPhase(now);
    final lunarStatus = AstronomyEngine.getLunarZodiacStatus(now);
    final hours = AstronomyEngine.getTodayPlanetaryHours(now);
    final bio = AstronomyEngine.calculateBiorhythm(profile.birthDate, now);

    return Scaffold(
      appBar: AppBar(
        title: const Text('تقویم نجومی، قمر و ساعات سعد'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ۱. کارت وضعیت قمر در عقرب و جایگاه ماه در بروج
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: lunarStatus.isQamarDarAqrab
                    ? const [Color(0xFF431623), Color(0xFF1F1633)]
                    : const [Color(0xFF0E3B36), Color(0xFF132242)],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: lunarStatus.isQamarDarAqrab
                    ? Colors.orangeAccent.withOpacity(0.65)
                    : AppTheme.turquoiseGlow.withOpacity(0.55),
                width: 1.3,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(lunarStatus.signSymbol, style: const TextStyle(fontSize: 38)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lunarStatus.statusTitle,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: lunarStatus.isQamarDarAqrab
                                  ? const Color(0xFFFFB74D)
                                  : AppTheme.brightGold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'امروز ${today.formatWithWeekDay()} • ماه در برج ${lunarStatus.signName} (${JalaliDate.toPersianDigits(lunarStatus.degreeInSign.toStringAsFixed(1))} درجه)',
                            style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 22, color: Colors.white24),
                Text(
                  lunarStatus.guidance,
                  style: const TextStyle(color: Colors.white, fontSize: 13.5, height: 1.8),
                ),
                const SizedBox(height: 12),
                _astroBullet('✅ امور پیشنهادی:', lunarStatus.recommendedActs, AppTheme.turquoiseGlow),
                const SizedBox(height: 6),
                _astroBullet('⚠️ احتیاط نجومی:', lunarStatus.cautionActs, const Color(0xFFFFCA28)),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ۲. کارت فاز زنده ماه در آسمان امشب
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(moon.emoji, style: const TextStyle(fontSize: 40)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              moon.phaseName,
                              style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'روشنایی قرص ماه: ٪${JalaliDate.toPersianDigits('${moon.illuminationPercent}')} • سن ماه: ${JalaliDate.toPersianDigits(moon.ageDays.toStringAsFixed(1))} روز',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: isDark ? Colors.white70 : Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    moon.spiritualMeaning,
                    style: const TextStyle(fontSize: 13.5, height: 1.75),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '💡 پیام راهگشا: ${moon.practicalAdvice}',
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
          const SizedBox(height: 16),

          // ۳. بیوریتم ۴ گانه امروز بر اساس تاریخ تولد شمسی کاربر
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.insights_rounded, color: AppTheme.royalGold),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'بیوریتم زنده امروز ${profile.displayName} (٪${JalaliDate.toPersianDigits('${bio.overallHarmony}')} هماهنگی)',
                          style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'محاسبه از زادروز شما (${JalaliDate.toPersianDigits('${bio.daysAlive}')} روز زیستن روی زمین)',
                    style: TextStyle(fontSize: 12, color: isDark ? Colors.white60 : Colors.black54),
                  ),
                  const SizedBox(height: 14),
                  _bioBar('توان جسمی و سرزندگی', bio.physical, const Color(0xFF2EC4B6), isDark),
                  const SizedBox(height: 8),
                  _bioBar('طراوت عاطفی و خلاقیت', bio.emotional, const Color(0xFFFF6B9D), isDark),
                  const SizedBox(height: 8),
                  _bioBar('تمرکز ذهنی و تحلیلی', bio.intellectual, const Color(0xFF7C83FD), isDark),
                  const SizedBox(height: 8),
                  _bioBar('بیداری شهود و حس ششم', bio.intuitive, AppTheme.royalGold, isDark),
                  const Divider(height: 22),
                  Text(
                    bio.summary,
                    style: const TextStyle(fontSize: 13.5, height: 1.75),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          // ۴. جدول ۲۴ ساعت کوکبی امروز (ساعات سعد و نحس سیاره‌ای)
          Row(
            children: [
              const Icon(Icons.access_time_filled_rounded, color: AppTheme.royalGold, size: 20),
              const SizedBox(width: 8),
              Text(
                'جدول ۲۴ ساعت کوکبی امروز (${today.weekDayName})',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...hours.map((h) => _buildHourTile(h, isDark)),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _astroBullet(String label, String text, Color labelColor) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(fontFamily: 'Vazirmatn', fontSize: 13, height: 1.7, color: Colors.white),
        children: [
          TextSpan(
            text: '$label ',
            style: TextStyle(fontWeight: FontWeight.w700, color: labelColor),
          ),
          TextSpan(text: text),
        ],
      ),
    );
  }

  Widget _bioBar(String label, int pct, Color color, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500)),
            Text(
              '٪${JalaliDate.toPersianDigits('$pct')}',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: color),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: pct / 100.0,
            minHeight: 7,
            backgroundColor: isDark ? Colors.white12 : Colors.black12,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _buildHourTile(PlanetaryHour h, bool isDark) {
    final Color badgeColor = h.qualityTier == 2
        ? const Color(0xFF1CC5A6)
        : (h.qualityTier == 1 ? AppTheme.royalGold : Colors.orangeAccent);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: h.isCurrentHour
            ? AppTheme.royalGold.withOpacity(isDark ? 0.16 : 0.12)
            : (isDark ? const Color(0xFF131C33) : Colors.white),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: h.isCurrentHour ? AppTheme.brightGold : badgeColor.withOpacity(0.28),
          width: h.isCurrentHour ? 1.6 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(h.symbol, style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'ساعت ${h.timeRangeLabel}',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                        ),
                        if (h.isCurrentHour) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.brightGold,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'اکنون',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.deepMidnight,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Text(
                      '${h.planetPersian} — ${h.planetTitle}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.white70 : Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  h.fortuneLevel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: badgeColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            h.bestFor,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.65,
              color: isDark ? Colors.white.withOpacity(0.88) : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
