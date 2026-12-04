import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../data/birth_fortunes_data.dart';
import '../models/user_model.dart';
import '../services/app_state_provider.dart';
import '../theme/app_theme.dart';
import '../utils/astronomy_engine.dart';
import '../utils/jalali_date.dart';

class BirthFortuneDetailScreen extends StatefulWidget {
  /// 'month' | 'animal' | 'astrology' | 'moon_rising' | 'numerology_tree'
  final String mode;

  const BirthFortuneDetailScreen({super.key, required this.mode});

  @override
  State<BirthFortuneDetailScreen> createState() => _BirthFortuneDetailScreenState();
}

class _BirthFortuneDetailScreenState extends State<BirthFortuneDetailScreen> {
  late int _selectedMonth;
  late int _selectedAnimalIdx;
  int _selectedTwoHourSlot = 2; // پیش‌فرض ۱۰ تا ۱۲ صبح (قابل تغییر توسط کاربر)

  @override
  void initState() {
    super.initState();
    final profile = context.read<AppStateProvider>().profile;
    _selectedMonth = profile?.birthMonth ?? 1;
    _selectedAnimalIdx = profile?.birthDate.chineseAnimalIndex ?? 4;
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();
    final profile = appState.profile!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (widget.mode == 'animal') {
      return _buildAnimalScreen(context, appState, profile, isDark);
    } else if (widget.mode == 'astrology') {
      return _buildAstrologyScreen(context, appState, profile, isDark);
    } else if (widget.mode == 'moon_rising') {
      return _buildMoonAndRisingScreen(context, profile, isDark);
    } else if (widget.mode == 'numerology_tree') {
      return _buildNumerologyAndTreeScreen(context, profile, isDark);
    }
    return _buildMonthScreen(context, appState, profile, isDark);
  }

  Widget _buildMonthScreen(
    BuildContext context,
    AppStateProvider appState,
    UserProfile profile,
    bool isDark,
  ) {
    final data = BirthFortunesRepository.getMonthData(_selectedMonth);
    final isUserOwnMonth = _selectedMonth == profile.birthMonth;
    final saveId = 'month_${data.month}';
    final isSaved = appState.isFortuneSaved(saveId);

    return Scaffold(
      appBar: AppBar(
        title: Text('طالع ماه تولد — ${data.monthName}'),
        actions: [
          IconButton(
            tooltip: 'ذخیره در نشان‌شده‌ها',
            icon: Icon(isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded),
            onPressed: () {
              appState.toggleSaveFortune(
                SavedFortuneItem(
                  id: saveId,
                  categoryTitle: 'فال ماه تولد',
                  title: 'طالع جامع متولدین ${data.monthName}',
                  subtitle: '${data.zodiacTitle} • عنصر ${data.element}',
                  content: '${data.personality}\n\nعشق و رابطه: ${data.loveAndRelationships}\n\nشغل و ثروت: ${data.careerAndWealth}',
                  advice: data.growthAdvice,
                  createdAtJalali: JalaliDate.now().formatFull(),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'کپی متن فال',
            icon: const Icon(Icons.copy_rounded),
            onPressed: () {
              Clipboard.setData(
                ClipboardData(
                  text: '✨ طالع متولدین ${data.monthName} (${data.zodiacTitle}) — اپلیکیشن فال نشان\n\n${data.personality}\n\n💎 سنگ خوش‌یمن: ${data.luckyStone}\n💡 توصیه: ${data.growthAdvice}',
                ),
              );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('متن طالع در حافظه کپی شد')),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // انتخابگر سریع ۱۲ ماه شمسی
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 12,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (ctx, idx) {
                final m = idx + 1;
                final selected = m == _selectedMonth;
                return ChoiceChip(
                  label: Text(
                    m == profile.birthMonth
                        ? '★ ${JalaliDate.monthNames[idx]}'
                        : JalaliDate.monthNames[idx],
                  ),
                  selected: selected,
                  selectedColor: AppTheme.royalGold,
                  labelStyle: TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected
                        ? AppTheme.deepMidnight
                        : (isDark ? Colors.white : Colors.black87),
                  ),
                  onSelected: (_) => setState(() => _selectedMonth = m),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // هدر باشکوه ماه
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1A274B), Color(0xFF0E3934)],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppTheme.royalGold.withOpacity(0.5)),
            ),
            child: Column(
              children: [
                Text(data.symbolIcon, style: const TextStyle(fontSize: 48)),
                const SizedBox(height: 6),
                Text(
                  'متولدین ${data.monthName}',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.brightGold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${data.zodiacTitle} • عنصر ${data.element} • سیاره حاکم: ${data.rulingPlanet}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13, color: Colors.white70),
                ),
                if (isUserOwnMonth) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.royalGold.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '✨ ماه تولد شما (${profile.displayName} — متولد ${profile.birthDate.formatFull()})',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.brightGold,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // کارت نشانه‌های خوش‌یمن
          Row(
            children: [
              Expanded(child: _miniInfoTile('سنگ ماه', data.luckyStone, Icons.diamond_outlined, isDark)),
              const SizedBox(width: 10),
              Expanded(child: _miniInfoTile('روز خوش‌یمن', data.luckyDay, Icons.wb_sunny_outlined, isDark)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _miniInfoTile('رنگ هماهنگ', data.luckyColor, Icons.palette_outlined, isDark)),
              const SizedBox(width: 10),
              Expanded(
                child: _miniInfoTile(
                  'اعداد شانس',
                  data.luckyNumbers.map((e) => JalaliDate.toPersianDigits('$e')).join(' ، '),
                  Icons.auto_awesome_outlined,
                  isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          _sectionCard('شخصیت‌شناسی و سرشت درونی', Icons.psychology_outlined, data.personality, isDark),
          _sectionCard('عشق، عواطف و رابطه', Icons.favorite_border_rounded, data.loveAndRelationships, isDark),
          _sectionCard('مسیر شغلی و برکت مالی', Icons.workspace_premium_outlined, data.careerAndWealth, isDark),
          _sectionCard('نقاط قوت برجسته', Icons.bolt_rounded, data.strengths, isDark),
          _sectionCard('پیام رشد و تعادل کیهانی', Icons.lightbulb_outline_rounded, data.growthAdvice, isDark),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.handshake_outlined, color: AppTheme.royalGold),
                      SizedBox(width: 8),
                      Text(
                        'هماهنگ‌ترین ماه‌ها برای دوستی و ازدواج',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: data.bestMatches
                        .map(
                          (m) => Chip(
                            avatar: const Icon(Icons.star_rounded, size: 16, color: AppTheme.royalGold),
                            label: Text(m, style: const TextStyle(fontWeight: FontWeight.w700)),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildAnimalScreen(
    BuildContext context,
    AppStateProvider appState,
    UserProfile profile,
    bool isDark,
  ) {
    final animal = BirthFortunesRepository.getAnimalData(_selectedAnimalIdx);
    final isOwn = _selectedAnimalIdx == profile.birthDate.chineseAnimalIndex;

    return Scaffold(
      appBar: AppBar(title: Text('طالع حیوان سال — ${animal.name}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SizedBox(
            height: 46,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: BirthFortunesRepository.animals.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (ctx, idx) {
                final a = BirthFortunesRepository.animals[idx];
                final sel = idx == _selectedAnimalIdx;
                return ChoiceChip(
                  label: Text('${a.emoji} ${a.name}'),
                  selected: sel,
                  selectedColor: AppTheme.royalGold,
                  labelStyle: TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                    color: sel ? AppTheme.deepMidnight : (isDark ? Colors.white : Colors.black87),
                  ),
                  onSelected: (_) => setState(() => _selectedAnimalIdx = idx),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF281C3D), Color(0xFF102A3A)],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppTheme.royalGold.withOpacity(0.45)),
            ),
            child: Column(
              children: [
                Text(animal.emoji, style: const TextStyle(fontSize: 54)),
                const SizedBox(height: 8),
                Text(
                  'نماد سال ${animal.name}',
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.brightGold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'عنصر پایه: ${animal.elementFixed} • قطب انرژی: ${animal.yinYang}',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                if (isOwn) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.royalGold.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '✨ نماد سال تولد شما (${JalaliDate.toPersianDigits('${profile.birthYear}')} شمسی)',
                      style: const TextStyle(
                        color: AppTheme.brightGold,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          _sectionCard('ویژگی‌های شخصیتی متولدین سال ${animal.name}', Icons.auto_awesome, animal.traits, isDark),
          _sectionCard('چشم‌انداز بخت شما در سال ۱۴۰۵', Icons.trending_up_rounded, animal.year1405Outlook, isDark),
          _sectionCard('مسیرهای شغلی هم‌سو', Icons.work_outline_rounded, animal.careerPath, isDark),
          _sectionCard('عشق و زندگی خانوادگی', Icons.favorite_border_rounded, animal.loveLife, isDark),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'بیشترین سازگاری با متولدین سال‌های:',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: animal.compatibleAnimals
                        .map((c) => Chip(label: Text(c, style: const TextStyle(fontWeight: FontWeight.w700))))
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAstrologyScreen(
    BuildContext context,
    AppStateProvider appState,
    UserProfile profile,
    bool isDark,
  ) {
    final bDate = profile.birthDate;
    final mData = BirthFortunesRepository.getMonthData(bDate.month);
    final aData = BirthFortunesRepository.getAnimalData(bDate.chineseAnimalIndex);
    final decan = bDate.day <= 10 ? 1 : (bDate.day <= 20 ? 2 : 3);
    final decanDesc = decan == 1
        ? 'دهه اول ماه (خالص‌ترین تجلی انرژی سیاره ${mData.rulingPlanet}؛ پیشگام، پرشور و دارای شهود مستقیم)'
        : decan == 2
            ? 'دهه دوم ماه (تعادل درخشان میان خرد و احساس؛ استراتژیست، خلاق و اثرگذار بر جمع)'
            : 'دهه سوم ماه (پختگی روح و دوراندیشی بالا؛ ترکیب تجربه عملی با افق دید وسیع)';

    // محاسبه عدد مسیر زندگی (Life Path Number)
    final digits = '${bDate.year}${bDate.month}${bDate.day}'.split('').map(int.parse);
    int lifeNum = digits.reduce((a, b) => a + b);
    while (lifeNum > 9) {
      lifeNum = '$lifeNum'.split('').map(int.parse).reduce((a, b) => a + b);
    }

    const lifePathMeanings = {
      1: 'عدد ۱ (رهبر مستقل): شما برای آغازگری، استقلال و خلق مسیرهای نو به دنیا آمده‌اید.',
      2: 'عدد ۲ (سفیر صلح و همدلی): قدرت شما در دیپلماسی، ظرافت روحی و ساختن پیوندهای عمیق است.',
      3: 'عدد ۳ (خالق الهام‌بخش): بیان شیوا، ذوق هنری و شادی‌بخشی موهبت الهی شماست.',
      4: 'عدد ۴ (معمار استوار): نظم، استقامت و بنا کردن بنیان‌های ماندگار راز موفقیت شماست.',
      5: 'عدد ۵ (جوینده آزادی): تحول، سفر، هوشمندی سریع و تجربه افق‌های تازه در سرشت شماست.',
      6: 'عدد ۶ (نگهبان مهر و زیبایی): مسئولیت‌پذیری، عشق به خانواده و هارمونی درونی گوهر شماست.',
      7: 'عدد ۷ (حکیم ژرف‌اندیش): تحلیل عمیق، معنویت، پژوهش و کشف رازهای هستی مسیر روح شماست.',
      8: 'عدد ۸ (مدیر توانمند و برکت‌ساز): مدیریت کلان، عدالت و دستیابی به استقلال و فراوانی مالی.',
      9: 'عدد ۹ (انسان‌دوست روشن‌بین): خرد کل‌نگر، بخشندگی، هنر والا و اثرگذاری ماندگار بر دیگران.',
    };

    return Scaffold(
      appBar: AppBar(title: const Text('شناسنامه جامع ستاره‌شناسی')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0E1B3D), Color(0xFF1E1238), Color(0xFF0D332E)],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppTheme.royalGold.withOpacity(0.55)),
            ),
            child: Column(
              children: [
                const Icon(Icons.public_rounded, size: 46, color: AppTheme.brightGold),
                const SizedBox(height: 10),
                Text(
                  'زایچه خورشیدی ${profile.displayName}',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.brightGold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'زادروز: ${bDate.formatWithWeekDay()}',
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  'سن کنونی: ${JalaliDate.toPersianDigits('${bDate.age}')} سال • ${JalaliDate.toPersianDigits('${bDate.daysUntilNextBirthday}')} روز مانده تا زادروز بعدی',
                  style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _sectionCard(
            'ترکیب منحصربه‌فرد ماه و سال شما',
            Icons.hub_outlined,
            'شما ترکیب کم‌نظیر «${mData.monthName} (${mData.zodiacTitle})» با عنصر «${mData.element}» و نماد سال «${aData.name} ${aData.emoji}» هستید. هم‌نشینی سیاره حاکم ${mData.rulingPlanet} با قطب انرژی ${aData.yinYang} به شما شخصیتی می‌بخشد که هم قدرت تصمیم‌گیری مستقل دارد و هم شهود عاطفی عمیقی در شناخت آدم‌ها به کار می‌گیرد.',
            isDark,
          ),
          _sectionCard(
            'دهه نجومی زادروز (دِکان ${JalaliDate.toPersianDigits('$decan')})',
            Icons.timelapse_rounded,
            decanDesc,
            isDark,
          ),
          _sectionCard(
            'عدد ارتعاشی مسیر زندگی: ${JalaliDate.toPersianDigits('$lifeNum')}',
            Icons.pin_outlined,
            lifePathMeanings[lifeNum] ?? '',
            isDark,
          ),
          _sectionCard(
            'درجه خورشیدی، قطب فصل و عنصر ۶۰ ساله',
            Icons.explore_outlined,
            '• درجه استقرار خورشید در برج تولد: درجه ${JalaliDate.toPersianDigits('${AstronomyEngine.getSolarDegreeInSign(bDate)}')} از ۳۰ درجه ${mData.zodiacTitle}\n'
            '• کیفیت کیهانی ماه تولد: ${AstronomyEngine.getModality(bDate.month)}\n'
            '• عنصر چرخه شصت‌ساله زادروز: ${AstronomyEngine.getSixtyYearStemElement(bDate.year)}',
            isDark,
          ),
          _sectionCard(
            'طلسم خوش‌یمنی و هماهنگی کیهانی',
            Icons.diamond_outlined,
            '• سنگ نگهبان انرژی شما: ${mData.luckyStone}\n'
            '• بهترین روز هفته برای آغاز کارهای مهم: ${mData.luckyDay}\n'
            '• طیف رنگی تقویت‌کننده هاله: ${mData.luckyColor}',
            isDark,
          ),
        ],
      ),
    );
  }

  /// ۴. صفحه اختصاصی «طالع ماه در زادروز و طالع ساعتی (رایزینگ)»
  Widget _buildMoonAndRisingScreen(
    BuildContext context,
    UserProfile profile,
    bool isDark,
  ) {
    final bDate = profile.birthDate;
    final moonBirth = AstronomyEngine.getBirthMoonProfile(bDate);
    final rising =
        AstronomyEngine.getRisingSign(bDate.month, _selectedTwoHourSlot);
    final weekdayInfo = AstronomyEngine.getBirthWeekdayRuler(bDate);

    const slotLabels = [
      '۰۶ تا ۰۸ صبح (طلوع)',
      '۰۸ تا ۱۰ صبح',
      '۱۰ تا ۱۲ ظهر',
      '۱۲ تا ۱۴ بعدازظهر',
      '۱۴ تا ۱۶ عصر',
      '۱۶ تا ۱۸ غروب',
      '۱۸ تا ۲۰ شب',
      '۲۰ تا ۲۲ شب',
      '۲۲ تا ۲۴ نیمه‌شب',
      '۰۰ تا ۰۲ بامداد',
      '۰۲ تا ۰۴ بامداد',
      '۰۴ تا ۰۶ سحر',
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('طالع قمری و طالع ساعتی تولد')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // هدر برج قمری زادروز
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1A143B), Color(0xFF0E2F3D)],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppTheme.royalGold.withOpacity(0.55)),
            ),
            child: Column(
              children: [
                Text(
                  moonBirth['phaseEmoji']!,
                  style: const TextStyle(fontSize: 48),
                ),
                const SizedBox(height: 8),
                Text(
                  'ماه در روز تولد شما: برج ${moonBirth['signName']}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.brightGold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${moonBirth['phaseName']} • روشنایی ماه در زادروز: ٪${JalaliDate.toPersianDigits(moonBirth['illumination']!)}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          _sectionCard(
            'سرشت عاطفی و روح پنهان (برج قمری)',
            Icons.nightlight_round,
            'در ستاره‌شناسی کهن، خورشید نشان‌دهنده شخصیت بیرونی شماست و «ماه زادروز» آینه احساسات عمیق، ناخودآگاه و نیازهای قلبی شماست.\n\n'
            'با استقرار ماه در درجه ${JalaliDate.toPersianDigits(moonBirth['degree']!)} برج «${moonBirth['signName']}» در روز تولدتان:\n${moonBirth['emotionalTrait']}',
            isDark,
          ),

          // کارت تعاملی طالع ساعتی (رایزینگ / طالع افق شرقی)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.wb_twilight_rounded,
                          color: AppTheme.royalGold, size: 22),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'محاسبه طالع ساعتی تولد (برج رایزینگ)',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'ساعت تقریبی به دنیا آمدن خود را انتخاب کنید تا برجی که در لحظه تولدتان از افق شرقی طلوع می‌کرد محاسبه شود:',
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.65,
                      color: isDark ? Colors.white70 : Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: List.generate(slotLabels.length, (i) {
                      final sel = _selectedTwoHourSlot == i;
                      return ChoiceChip(
                        label: Text(
                          slotLabels[i],
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                            color: sel
                                ? AppTheme.deepMidnight
                                : (isDark ? Colors.white : Colors.black87),
                          ),
                        ),
                        selected: sel,
                        selectedColor: AppTheme.royalGold,
                        onSelected: (_) =>
                            setState(() => _selectedTwoHourSlot = i),
                      );
                    }),
                  ),
                  const Divider(height: 24),
                  Row(
                    children: [
                      Text(rising['signSymbol']!,
                          style: const TextStyle(fontSize: 32)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'طالع ساعتی (افق طلوع): برج ${rising['signName']}',
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.turquoiseGlow,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    rising['persona']!,
                    style: const TextStyle(fontSize: 14, height: 1.8),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          _sectionCard(
            'سیاره روز هفته تولد شما (${weekdayInfo['day']})',
            Icons.public_rounded,
            'کوکب حاکم بر روز تولد شما: ${weekdayInfo['planet']}\n\n${weekdayInfo['gift']}',
            isDark,
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  /// ۵. صفحه اختصاصی «فال اعداد تولد، سال شخصی ۱۴۰۵ و درخت سرشت»
  Widget _buildNumerologyAndTreeScreen(
    BuildContext context,
    UserProfile profile,
    bool isDark,
  ) {
    final bDate = profile.birthDate;
    final today = JalaliDate.now();
    final lifeNum = AstronomyEngine.getLifePathNumber(bDate);
    final personalYear = AstronomyEngine.getPersonalYearNumber(bDate, today);
    final treeInfo = AstronomyEngine.getBirthSacredTree(bDate);
    final weekdayInfo = AstronomyEngine.getBirthWeekdayRuler(bDate);

    const personalYearMeanings = {
      1: 'سال آغازهای بزرگ و کاشتن بذر نو! سال جاری برای شما سال استقلال، شروع شغل یا پروژه جدید و باز شدن صفحه‌ای کاملاً تازه در زندگی است.',
      2: 'سال پیوند، صبر شیرین و همکاری! در این سال روابط عاطفی، نامزدی، شراکت‌های دوطرفه و دیپلماسی آرام بیشترین برکت را برایتان دارد.',
      3: 'سال شکوفایی، شادی و درخشش اجتماعی! خلاقیت، سفر، یادگیری، گسترش دایره دوستان و بیان ایده‌ها در سال جاری به اوج می‌رسد.',
      4: 'سال ساختن بنیان‌های محکم مالی و کاری! نظم، پس‌انداز، خرید ملک یا تثبیت جایگاه حرفه‌ای مهم‌ترین دستاورد شما در این سال است.',
      5: 'سال تحول، آزادی و فرصت‌های غیرمنتظره! منتظر سفرهای تازه، جابه‌جایی‌های مثبت و خروج از یکنواختی سال‌های گذشته باشید.',
      6: 'سال مهر، خانواده و زیبایی! کانون خانه، ازدواج، مسئولیت‌های شیرین خانوادگی و ارتقای آرامش محل زندگی محور اصلی امسال شماست.',
      7: 'سال خرد، شهود و ارتقای تخصصی! بهترین سال برای مطالعه عمیق، آرامش درونی، پژوهش و برنامه‌ریزی استراتژیک برای جهش بزرگ سال بعد.',
      8: 'سال برداشت مالی، قدرت و مدیریت! ثمره زحمات سال‌های گذشته‌تان امسال به شکل ارتقای شغلی، سود مالی و اعتبار اجتماعی به بار می‌نشیند.',
      9: 'سال تکمیل چرخه و رهایی باشکوه! کارهای ناتمام به سرانجام می‌رسند، موانع کهنه کنار می‌روند و آماده ورود به یک دوره ۹ ساله جدید می‌شوید.',
    };

    const birthDayArchetypes = {
      1: 'خورشیدی، مستقل و دارای ذهن مبتکر',
      2: 'مهربان، صلح‌ساز و دارای هوش عاطفی ظریف',
      3: 'خوش‌بیان، پرنشاط و هنرمند در ارتباط',
      4: 'منظم، قابل اعتماد و معمار اهداف بزرگ',
      5: 'پویا، تیزهوش و عاشق تجربه‌های نو',
      6: 'خانواده‌دوست، باوقار و حامی عزیزان',
      7: 'عمیق، تحلیل‌گر و دارای حس ششم بیدار',
      8: 'باصلابت، مدیر و مستعد موفقیت اقتصادی',
      9: 'بخشنده، کل‌نگر و الهام‌بخش جمع',
    };
    int dayRoot = bDate.day;
    while (dayRoot > 9) {
      dayRoot = '$dayRoot'.split('').map(int.parse).reduce((a, b) => a + b);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('فال اعداد تولد و درخت سرشت')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF14332E), Color(0xFF182246)],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppTheme.royalGold.withOpacity(0.55)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _numBadge('عدد مسیر زندگی',
                        JalaliDate.toPersianDigits('$lifeNum')),
                    _numBadge(
                        'عدد سال ${JalaliDate.toPersianDigits('${today.year}')}',
                        JalaliDate.toPersianDigits('$personalYear')),
                    _numBadge(
                        'عدد روز تولد', JalaliDate.toPersianDigits('$dayRoot')),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'بر اساس زادروز ${bDate.formatFull()} (${weekdayInfo['day']})',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          _sectionCard(
            'طالع سال شخصی شما در سال ${JalaliDate.toPersianDigits('${today.year}')} (عدد ${JalaliDate.toPersianDigits('$personalYear')})',
            Icons.auto_graph_rounded,
            personalYearMeanings[personalYear] ?? '',
            isDark,
          ),

          _sectionCard(
            'درخت سرشت زادروز: ${treeInfo['tree']}',
            Icons.park_outlined,
            treeInfo['trait']!,
            isDark,
          ),

          _sectionCard(
            'رمز عدد روز تولد (${JalaliDate.toPersianDigits('${bDate.day}')} ${bDate.monthName})',
            Icons.filter_9_plus_rounded,
            'ارتعاش پایه روز ${JalaliDate.toPersianDigits('${bDate.day}')} ماه به عدد «${JalaliDate.toPersianDigits('$dayRoot')}» می‌رسد: شما فردی ${birthDayArchetypes[dayRoot]} هستید و ترکیب آن با عدد مسیر زندگی ${JalaliDate.toPersianDigits('$lifeNum')} به شما استعدادی کم‌نظیر برای رسیدن به استقلال فکری و آرامش درونی می‌دهد.',
            isDark,
          ),

          _sectionCard(
            'طالع روز هفته تولد (${weekdayInfo['day']})',
            Icons.wb_sunny_outlined,
            'سیاره نگهبان روز تولد شما «${weekdayInfo['planet']}» است.\n${weekdayInfo['gift']}',
            isDark,
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _numBadge(String label, String val) {
    return Column(
      children: [
        Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppTheme.royalGold.withOpacity(0.18),
            border: Border.all(color: AppTheme.brightGold, width: 1.5),
          ),
          child: Center(
            child: Text(
              val,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppTheme.brightGold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 11.5, color: Colors.white),
        ),
      ],
    );
  }

  Widget _miniInfoTile(String label, String value, IconData icon, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF131C33) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.royalGold.withOpacity(0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppTheme.royalGold),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  color: isDark ? Colors.white60 : Colors.black54,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard(String title, IconData icon, String body, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: AppTheme.royalGold, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                body,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.8,
                  color: isDark ? Colors.white.withOpacity(0.9) : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
