import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/user_model.dart';
import '../services/app_state_provider.dart';
import '../services/hafez_service.dart';
import '../theme/app_theme.dart';
import '../utils/jalali_date.dart';

class HafezScreen extends StatefulWidget {
  const HafezScreen({super.key});

  @override
  State<HafezScreen> createState() => _HafezScreenState();
}

class _HafezScreenState extends State<HafezScreen> with SingleTickerProviderStateMixin {
  FullHafezGhazal? _selectedGhazal;
  String _intentionCategory = 'general';
  bool _isRevealing = false;
  int _drawSeed = 1;
  late AnimationController _glowController;
  final TextEditingController _numberCtrl = TextEditingController();

  static const List<Map<String, String>> _intentions = [
    {'id': 'general', 'label': '✨ نیت کلی قلبی'},
    {'id': 'love', 'label': '💞 مهر و وصال'},
    {'id': 'career', 'label': '💼 کار و روزی'},
    {'id': 'knot', 'label': '🗝️ گشایش حاجت'},
    {'id': 'travel', 'label': '🧭 سفر و حرکت'},
  ];

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    // پیش‌بارگذاری ۴۹۵ غزل برای پاسخ آنی
    HafezService.loadAllGhazals();
  }

  @override
  void dispose() {
    _glowController.dispose();
    _numberCtrl.dispose();
    super.dispose();
  }

  Future<void> _drawFal() async {
    HapticFeedback.mediumImpact();
    setState(() => _isRevealing = true);
    final results = await Future.wait([
      HafezService.drawRandomGhazal(),
      Future<void>.delayed(const Duration(milliseconds: 850)),
    ]);
    final ghazal = results[0] as FullHafezGhazal;
    if (!mounted) return;
    setState(() {
      _selectedGhazal = ghazal;
      _drawSeed = DateTime.now().millisecondsSinceEpoch;
      _isRevealing = false;
    });
  }

  Future<void> _openByNumberDialog() async {
    _numberCtrl.clear();
    final chosen = await showDialog<int>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('گشودن غزل با شماره (۱ تا ۴۹۵)'),
          content: TextField(
            controller: _numberCtrl,
            keyboardType: TextInputType.number,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'مثلاً: ۱ یا ۲۵۵ یا ۴۹۵',
              prefixIcon: const Icon(Icons.tag_rounded, color: AppTheme.royalGold),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('انصراف'),
            ),
            ElevatedButton(
              onPressed: () {
                final normalized = _numberCtrl.text
                    .trim()
                    .replaceAll('۰', '0')
                    .replaceAll('۱', '1')
                    .replaceAll('۲', '2')
                    .replaceAll('۳', '3')
                    .replaceAll('۴', '4')
                    .replaceAll('۵', '5')
                    .replaceAll('۶', '6')
                    .replaceAll('۷', '7')
                    .replaceAll('۸', '8')
                    .replaceAll('۹', '9');
                final numVal = int.tryParse(normalized);
                if (numVal != null && numVal >= 1 && numVal <= 495) {
                  Navigator.pop(ctx, numVal);
                }
              },
              child: const Text('مشاهده غزل'),
            ),
          ],
        );
      },
    );

    if (chosen != null) {
      final ghazal = await HafezService.getByNumber(chosen);
      if (!mounted) return;
      setState(() {
        _selectedGhazal = ghazal;
        _drawSeed = chosen * 37;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('تفأل به ۴۹۵ غزل حافظ'),
        actions: [
          IconButton(
            tooltip: 'جستجوی شماره غزل (۱ تا ۴۹۵)',
            icon: const Icon(Icons.dialpad_rounded),
            onPressed: _openByNumberDialog,
          ),
          if (_selectedGhazal != null)
            IconButton(
              tooltip: 'ذخیره در نشان‌شده‌ها',
              icon: Icon(
                appState.isFortuneSaved('hafez_${_selectedGhazal!.number}')
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
              ),
              onPressed: () {
                final g = _selectedGhazal!;
                appState.toggleSaveFortune(
                  SavedFortuneItem(
                    id: 'hafez_${g.number}',
                    categoryTitle: 'فال حافظ شیرازی',
                    title: g.title,
                    subtitle: '${JalaliDate.toPersianDigits('${g.coupletCount}')} بیت از دیوان کامل',
                    content: '${g.verses.join('\n')}\n\nتفسیر: ${g.interpretation}',
                    advice: g.wisdomAdvice,
                    createdAtJalali: JalaliDate.now().formatFull(),
                  ),
                );
              },
            ),
        ],
      ),
      body: _selectedGhazal == null
          ? _buildNiyyatView(isDark)
          : _buildPoemView(_selectedGhazal!, isDark),
    );
  }

  Widget _buildNiyyatView(bool isDark) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.royalGold.withOpacity(0.14),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.royalGold.withOpacity(0.35)),
              ),
              child: const Text(
                '📚 دیوان کامل و آفلاین (۴۹۵ غزل به تصحیح قزوینی و غنی)',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.brightGold,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'موضوع نیت قلبی خود را انتخاب کنید:',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white70 : Colors.black87,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: _intentions.map((item) {
                final sel = _intentionCategory == item['id'];
                return ChoiceChip(
                  label: Text(item['label']!),
                  selected: sel,
                  selectedColor: AppTheme.royalGold,
                  labelStyle: TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontSize: 12.5,
                    fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                    color: sel ? AppTheme.deepMidnight : (isDark ? Colors.white : Colors.black87),
                  ),
                  onSelected: (_) => setState(() => _intentionCategory = item['id']!),
                );
              }).toList(),
            ),
            const SizedBox(height: 28),
            AnimatedBuilder(
              animation: _glowController,
              builder: (context, child) {
                return GestureDetector(
                  onTap: _isRevealing ? null : _drawFal,
                  child: Container(
                    width: 190,
                    height: 190,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const RadialGradient(
                        colors: [Color(0xFF1D4E4A), Color(0xFF0E1D3A)],
                      ),
                      border: Border.all(
                        color: AppTheme.royalGold.withOpacity(0.5 + 0.4 * _glowController.value),
                        width: 2.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.royalGold.withOpacity(0.18 + 0.22 * _glowController.value),
                          blurRadius: 34,
                          spreadRadius: 6,
                        ),
                      ],
                    ),
                    child: Center(
                      child: _isRevealing
                          ? const CircularProgressIndicator(color: AppTheme.brightGold)
                          : const Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.menu_book_rounded, size: 54, color: AppTheme.brightGold),
                                SizedBox(height: 10),
                                Text(
                                  'لمس برای گشودن فال',
                                  style: TextStyle(
                                    color: AppTheme.brightGold,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 26),
            const Text(
              'ای حافظ شیرازی! تو محرم هر رازی!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.brightGold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'چشمان خود را ببندید، نفس عمیقی بکشید و نیت قلبی خود را در دل بگذرانید:\n«تو را به شاخ نباتت قسم می‌دهم که هر آنچه صلاح و خیر من است در آینه غزلت آشکار سازی...»\nسپس دایره طلایی بالا را لمس کنید.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.85,
                color: isDark ? Colors.white70 : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPoemView(FullHafezGhazal ghazal, bool isDark) {
    final shahed = ghazal.getShahedCouplet(_drawSeed);
    final intentionNote = HafezService.getIntentionSpecificNote(_intentionCategory, ghazal);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF102A2E), Color(0xFF161F3B)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppTheme.royalGold.withOpacity(0.55), width: 1.4),
          ),
          child: Column(
            children: [
              Text(
                'غزل شماره ${JalaliDate.toPersianDigits('${ghazal.number}')} از ۴۹۵',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.brightGold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${JalaliDate.toPersianDigits('${ghazal.coupletCount}')} بیت کامل از دیوان خواجه شمس‌الدین محمد حافظ',
                style: const TextStyle(fontSize: 12, color: Colors.white60),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(color: Colors.white24),
              ),
              ...List.generate(ghazal.verses.length ~/ 2, (idx) {
                final m1 = ghazal.verses[idx * 2];
                final m2 = ghazal.verses[idx * 2 + 1];
                final isShahed = shahed.length == 2 && shahed[0] == m1;
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: isShahed
                      ? const EdgeInsets.symmetric(horizontal: 12, vertical: 10)
                      : EdgeInsets.zero,
                  decoration: isShahed
                      ? BoxDecoration(
                          color: AppTheme.royalGold.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppTheme.royalGold.withOpacity(0.45)),
                        )
                      : null,
                  child: Column(
                    children: [
                      if (isShahed)
                        const Padding(
                          padding: EdgeInsets.only(bottom: 4),
                          child: Text(
                            '✨ بیت شاهد فال شما',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.brightGold,
                            ),
                          ),
                        ),
                      Text(
                        m1,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.75,
                        ),
                      ),
                      Text(
                        m2,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFFE6DFD3),
                          height: 1.75,
                        ),
                      ),
                    ],
                  ),
                );
              }),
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
                    Icon(Icons.auto_awesome_rounded, color: AppTheme.royalGold),
                    SizedBox(width: 8),
                    Text(
                      'تعبیر جامع و پیام لسان‌الغیب',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  ghazal.interpretation,
                  style: TextStyle(
                    fontSize: 14.5,
                    height: 1.85,
                    color: isDark ? Colors.white.withOpacity(0.92) : Colors.black87,
                  ),
                ),
                const Divider(height: 24),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.royalGold.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.royalGold.withOpacity(0.28)),
                  ),
                  child: Text(
                    intentionNote,
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.75,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ),
                if (ghazal.wisdomAdvice.trim().isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.tips_and_updates_outlined, color: AppTheme.turquoiseGlow, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'توصیه حکیمانه: ${ghazal.wisdomAdvice}',
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.75,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.turquoiseGlow,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  Clipboard.setData(
                    ClipboardData(
                      text: '📜 ${ghazal.title} — اپلیکیشن فال نشان\n\n${ghazal.verses.join('\n')}\n\n✨ تعبیر: ${ghazal.interpretation}\n\n💡 توصیه: ${ghazal.wisdomAdvice}',
                    ),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('غزل کامل و تعبیر در حافظه کپی شد')),
                  );
                },
                icon: const Icon(Icons.copy_rounded),
                label: const Text('کپی غزل و تعبیر'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => setState(() => _selectedGhazal = null),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('نیت دوباره'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
