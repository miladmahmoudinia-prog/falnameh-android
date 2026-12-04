import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/birth_fortunes_data.dart';
import '../services/app_state_provider.dart';
import '../theme/app_theme.dart';
import '../utils/astronomy_engine.dart';
import '../utils/jalali_date.dart';
import 'abjad_and_gems_screens.dart';
import 'birth_fortune_detail_screen.dart';
import 'cosmic_almanac_screen.dart';
import 'daily_coffee_tarot_screens.dart';
import 'hafez_screen.dart';
import 'marriage_compatibility_screen.dart';
import 'onboarding_screen.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const HomeDashboardTab(),
      const SavedFortunesTab(),
      const ProfileSettingsTab(),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        indicatorColor: AppTheme.royalGold.withOpacity(0.25),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome_rounded, color: AppTheme.royalGold),
            label: 'تارم فال‌ها',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmarks_outlined),
            selectedIcon: Icon(Icons.bookmarks_rounded, color: AppTheme.royalGold),
            label: 'نشان‌شده‌ها',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded, color: AppTheme.royalGold),
            label: 'زایچه من',
          ),
        ],
      ),
    );
  }
}

class HomeDashboardTab extends StatelessWidget {
  const HomeDashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();
    final profile = appState.profile!;
    final bDate = profile.birthDate;
    final mData = BirthFortunesRepository.getMonthData(bDate.month);
    final aData = BirthFortunesRepository.getAnimalData(bDate.chineseAnimalIndex);
    final today = JalaliDate.now();
    final moon = AstronomyEngine.getMoonPhase();
    final lunarStatus = AstronomyEngine.getLunarZodiacStatus();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset('assets/images/app_logo.png', width: 28, height: 28),
            ),
            const SizedBox(width: 8),
            const Text('فال نشان'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: appState.isDarkMode ? 'تم روشن' : 'تم شب پرستاره',
            icon: Icon(appState.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
            onPressed: () => appState.toggleTheme(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          // کارت ویژه زایچه شخصی کاربر (اولویت اول: اطلاعات تولد)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF142244), Color(0xFF0E3D37)],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppTheme.royalGold.withOpacity(0.55), width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.22),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: AppTheme.royalGold.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.royalGold.withOpacity(0.5)),
                      ),
                      child: Center(
                        child: Text(mData.symbolIcon, style: const TextStyle(fontSize: 28)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'سلام، ${profile.displayName} عزیز ✨',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.brightGold,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'امروز: ${today.formatWithWeekDay()}',
                            style: const TextStyle(fontSize: 12.5, color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _badgePill('🎂 متولد ${bDate.formatFull()}'),
                    _badgePill('🔥 عنصر ${mData.element}'),
                    _badgePill('${aData.emoji} سال ${aData.name}'),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const DailyFortuneScreen()),
                      );
                    },
                    icon: const Icon(Icons.wb_sunny_rounded, size: 19),
                    label: const Text('مشاهده طالع اختصاصی امروز شما'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // نوار زنده وضعیت آسمان، فاز ماه، قمر در عقرب و ساعات سعد کوکبی
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CosmicAlmanacScreen()),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF131C33) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: lunarStatus.isQamarDarAqrab
                      ? Colors.orangeAccent.withOpacity(0.6)
                      : AppTheme.turquoiseGlow.withOpacity(0.4),
                ),
              ),
              child: Row(
                children: [
                  Text(moon.emoji, style: const TextStyle(fontSize: 30)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${moon.phaseName} • روشنایی ٪${JalaliDate.toPersianDigits('${moon.illuminationPercent}')}',
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          lunarStatus.isQamarDarAqrab
                              ? '⚠️ احتیاط: ماه در برج عقرب قرار دارد • مشاهده ساعات سعد'
                              : '✨ ماه در برج ${lunarStatus.signName} (خارج از قمر در عقرب) • ساعات سعد',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: lunarStatus.isQamarDarAqrab
                                ? Colors.orangeAccent
                                : AppTheme.turquoiseGlow,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 15, color: AppTheme.royalGold),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),

          // بخش اول: فال‌های زایچه و تولد (اولویت اصلی)
          _sectionHeader('طالع‌بینی زادروز و ستاره‌شناسی', Icons.stars_rounded, isDark),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.18,
            children: [
              _fortuneCard(
                context: context,
                title: 'فال ماه تولد',
                subtitle: 'ویژه ${mData.monthName} و ۱۲ ماه',
                emoji: mData.symbolIcon,
                accent: const Color(0xFFD4AF37),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const BirthFortuneDetailScreen(mode: 'month')),
                ),
              ),
              _fortuneCard(
                context: context,
                title: 'فال حیوان سال',
                subtitle: 'نماد ${aData.name} و ۱۲ سال',
                emoji: aData.emoji,
                accent: const Color(0xFF1CC5A6),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const BirthFortuneDetailScreen(mode: 'animal')),
                ),
              ),
              _fortuneCard(
                context: context,
                title: 'شناسنامه نجومی',
                subtitle: 'برج، دکان و عدد زندگی',
                emoji: '🌌',
                accent: const Color(0xFF7C83FD),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const BirthFortuneDetailScreen(mode: 'astrology')),
                ),
              ),
              _fortuneCard(
                context: context,
                title: 'فال ازدواج و تفاهم',
                subtitle: 'تطابق دو تاریخ تولد شمسی',
                emoji: '💞',
                accent: const Color(0xFFFF6B9D),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MarriageCompatibilityScreen()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),

          // بخش دوم: تفأل و فال‌های سنتی و شهودی
          _sectionHeader('تفأل، نقش‌خوانی و علوم کهن', Icons.menu_book_rounded, isDark),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.18,
            children: [
              _fortuneCard(
                context: context,
                title: 'فال حافظ شیرازی',
                subtitle: '۴۹۵ غزل کامل با تفسیر',
                emoji: '📜',
                accent: const Color(0xFF2EC4B6),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HafezScreen()),
                ),
              ),
              _fortuneCard(
                context: context,
                title: 'فال قهوه سنتی',
                subtitle: 'نقش‌های لبه، دیواره و کف',
                emoji: '☕',
                accent: const Color(0xFFC68B59),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CoffeeFortuneScreen()),
                ),
              ),
              _fortuneCard(
                context: context,
                title: 'فال تاروت کبیر',
                subtitle: 'چیدمان گذشته، حال و آینده',
                emoji: '🃏',
                accent: const Color(0xFFB983FF),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TarotScreen()),
                ),
              ),
              _fortuneCard(
                context: context,
                title: 'فال ابجد کبیر',
                subtitle: 'محاسبه حروف نام و طالع',
                emoji: '🔢',
                accent: const Color(0xFFF6AE2D),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AbjadScreen()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // کارت عریض سنگ‌های ماه تولد
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              leading: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppTheme.royalGold.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.diamond_rounded, color: AppTheme.royalGold),
              ),
              title: const Text(
                'سنگ‌های خوش‌یمن ماه تولد',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
              subtitle: Text(
                'سنگ اختصاصی شما: ${mData.luckyStone}',
                style: const TextStyle(fontSize: 12.5),
              ),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GemstonesGuideScreen()),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _badgePill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget _sectionHeader(String title, IconData icon, bool isDark) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.royalGold, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 16.5,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white : const Color(0xFF1F2430),
          ),
        ),
      ],
    );
  }

  Widget _fortuneCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String emoji,
    required Color accent,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF131C33) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: accent.withOpacity(0.35), width: 1.1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: accent.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(child: Text(emoji, style: const TextStyle(fontSize: 22))),
                ),
                Icon(Icons.arrow_outward_rounded, size: 18, color: accent),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: isDark ? Colors.white60 : Colors.black54,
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

class SavedFortunesTab extends StatelessWidget {
  const SavedFortunesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();
    final items = appState.savedFortunes;

    return Scaffold(
      appBar: AppBar(title: const Text('گنجینه فال‌های نشان‌شده')),
      body: items.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.bookmarks_outlined, size: 60, color: AppTheme.royalGold),
                    SizedBox(height: 16),
                    Text(
                      'هنوز فالی را نشان نکرده‌اید',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'در صفحات فال حافظ یا طالع ماه تولد، با زدن دکمه نشانک در بالای صفحه می‌توانید فال‌های محبوبتان را اینجا نگه دارید.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13.5, height: 1.7),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (ctx, idx) {
                final f = items[idx];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${f.categoryTitle} • ${f.createdAtJalali}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.royalGold,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded, size: 20),
                              onPressed: () => appState.removeSavedFortune(f.id),
                            ),
                          ],
                        ),
                        Text(
                          f.title,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          f.content,
                          maxLines: 5,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13.5, height: 1.75),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class ProfileSettingsTab extends StatelessWidget {
  const ProfileSettingsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();
    final profile = appState.profile!;
    final bDate = profile.birthDate;
    final mData = BirthFortunesRepository.getMonthData(bDate.month);
    final aData = BirthFortunesRepository.getAnimalData(bDate.chineseAnimalIndex);

    return Scaffold(
      appBar: AppBar(title: const Text('زایچه و تنظیمات من')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: AppTheme.royalGold.withOpacity(0.2),
                    child: Text(mData.symbolIcon, style: const TextStyle(fontSize: 34)),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    profile.displayName,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'متولد ${bDate.formatWithWeekDay()}',
                    style: const TextStyle(fontSize: 13.5, color: AppTheme.royalGold),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _statCol('سن شمسی', '${JalaliDate.toPersianDigits('${bDate.age}')} سال'),
                      _statCol('برج خورشیدی', mData.zodiacTitle.replaceAll('برج ', '')),
                      _statCol('نماد سال', '${aData.emoji} ${aData.name}'),
                    ],
                  ),
                  const SizedBox(height: 18),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const OnboardingScreen(isEditing: true)),
                      );
                    },
                    icon: const Icon(Icons.edit_calendar_rounded),
                    label: const Text('ویرایش نام و تاریخ تولد شمسی'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('تم شب پرستاره (تاریک)', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: const Text('نمای طلایی و سرمه‌ای مخصوص مطالعه آرام در شب'),
                  secondary: const Icon(Icons.dark_mode_rounded, color: AppTheme.royalGold),
                  value: appState.isDarkMode,
                  activeColor: AppTheme.royalGold,
                  onChanged: (v) => appState.setDarkMode(v),
                ),
                const Divider(height: 1),
                const ListTile(
                  leading: Icon(Icons.verified_user_outlined, color: AppTheme.turquoiseGlow),
                  title: Text('حریم خصوصی ۱۰۰٪ آفلاین', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('اطلاعات تولد شما صرفاً در حافظه گوشی خودتان ذخیره می‌شود و بدون تبلیغات است.'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded, color: AppTheme.royalGold),
                  title: const Text('درباره فال نشان', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('نسخه ${JalaliDate.toPersianDigits('1.0.0')} • کامپایل نیتیو Flutter'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCol(String label, String val) {
    return Column(
      children: [
        Text(val, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        const SizedBox(height: 3),
        Text(label, style: const TextStyle(fontSize: 11.5, color: Colors.grey)),
      ],
    );
  }
}
