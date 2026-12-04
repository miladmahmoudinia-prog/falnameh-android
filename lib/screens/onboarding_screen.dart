import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_model.dart';
import '../services/app_state_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/jalali_birth_picker.dart';
import 'main_shell_screen.dart';

class OnboardingScreen extends StatefulWidget {
  final bool isEditing;

  const OnboardingScreen({super.key, this.isEditing = false});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final TextEditingController _nameController = TextEditingController();
  int _year = 1375;
  int _month = 1;
  int _day = 1;
  String _gender = 'unspecified';

  @override
  void initState() {
    super.initState();
    final existing = context.read<AppStateProvider>().profile;
    if (existing != null) {
      _nameController.text = existing.name;
      _year = existing.birthYear;
      _month = existing.birthMonth;
      _day = existing.birthDay;
      _gender = existing.gender;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final profile = UserProfile(
      name: _nameController.text.trim(),
      birthYear: _year,
      birthMonth: _month,
      birthDay: _day,
      gender: _gender,
    );
    await context.read<AppStateProvider>().saveProfile(profile);
    if (!mounted) return;
    if (widget.isEditing) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainShellScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: widget.isEditing
          ? AppBar(title: const Text('ویرایش اطلاعات تولد'))
          : null,
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark
              ? const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF070B17),
                    Color(0xFF121D38),
                    Color(0xFF0A1B1E),
                  ],
                )
              : const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFFAF6ED),
                    Color(0xFFF0E6D2),
                  ],
                ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (!widget.isEditing) ...[
                    Container(
                      width: 108,
                      height: 108,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.royalGold.withOpacity(0.35),
                            blurRadius: 28,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: Image.asset(
                          'assets/images/app_logo.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'فال نشان',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.brightGold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'آینه ستارگان، طالع تولد خورشیدی و تفأل اصیل ایرانی',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? Colors.white70 : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 28),
                  ],
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF141F38).withOpacity(0.92)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: AppTheme.royalGold.withOpacity(0.35),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(isDark ? 0.35 : 0.08),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.auto_awesome, color: AppTheme.royalGold, size: 22),
                            const SizedBox(width: 8),
                            Text(
                              'تنظیم شناسنامه نجومی شما',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: isDark ? Colors.white : const Color(0xFF1F2430),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'با ثبت تاریخ تولد شمسی، تمام فال‌های ماه تولد، حیوان سال، برج نجومی و طالع روزانه دقیقاً بر اساس زایچه شما محاسبه می‌شوند.',
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.6,
                            color: isDark ? Colors.white70 : Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 20),
                        TextField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            labelText: 'نام یا لقب شما (اختیاری)',
                            hintText: 'مثلاً: میلاد',
                            prefixIcon: const Icon(Icons.person_outline_rounded, color: AppTheme.royalGold),
                            filled: true,
                            fillColor: isDark
                                ? Colors.white.withOpacity(0.05)
                                : Colors.black.withOpacity(0.03),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: AppTheme.royalGold.withOpacity(0.3)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: AppTheme.royalGold.withOpacity(0.3)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        JalaliBirthPicker(
                          selectedYear: _year,
                          selectedMonth: _month,
                          selectedDay: _day,
                          onChanged: (y, m, d) {
                            setState(() {
                              _year = y;
                              _month = m;
                              _day = d;
                            });
                          },
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'جنسیت (برای شخصی‌سازی لحن تعبیر)',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.white70 : Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _buildGenderChip('خانم', 'female', Icons.female_rounded, isDark),
                            const SizedBox(width: 8),
                            _buildGenderChip('آقا', 'male', Icons.male_rounded, isDark),
                            const SizedBox(width: 8),
                            _buildGenderChip('ترجیح نمی‌دهم', 'unspecified', Icons.stars_rounded, isDark),
                          ],
                        ),
                        const SizedBox(height: 26),
                        ElevatedButton.icon(
                          onPressed: _submit,
                          icon: const Icon(Icons.nightlight_round, size: 20),
                          label: Text(
                            widget.isEditing ? 'ذخیره تغییرات' : 'ورود به دنیای فال نشان',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGenderChip(String label, String val, IconData icon, bool isDark) {
    final selected = _gender == val;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => setState(() => _gender = val),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: selected
                ? AppTheme.royalGold.withOpacity(0.22)
                : (isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.03)),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppTheme.royalGold : Colors.transparent,
              width: 1.4,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 18,
                color: selected
                    ? AppTheme.royalGold
                    : (isDark ? Colors.white60 : Colors.black54),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? (isDark ? AppTheme.brightGold : const Color(0xFF7A5A0F))
                      : (isDark ? Colors.white70 : Colors.black87),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
