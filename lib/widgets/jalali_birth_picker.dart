import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/jalali_date.dart';

class JalaliBirthPicker extends StatelessWidget {
  final int selectedYear;
  final int selectedMonth;
  final int selectedDay;
  final void Function(int year, int month, int day) onChanged;

  const JalaliBirthPicker({
    super.key,
    required this.selectedYear,
    required this.selectedMonth,
    required this.selectedDay,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final nowYear = JalaliDate.now().year;
    final years = List<int>.generate(nowYear - 1310 + 1, (i) => nowYear - i);
    final maxDays = JalaliDate.daysInMonth(selectedYear, selectedMonth);
    final validDay = selectedDay > maxDays ? maxDays : selectedDay;
    final days = List<int>.generate(maxDays, (i) => i + 1);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        // روز
        Expanded(
          flex: 2,
          child: _buildDropdown<int>(
            context: context,
            isDark: isDark,
            label: 'روز',
            value: validDay,
            items: days
                .map((d) => DropdownMenuItem(
                      value: d,
                      child: Text(JalaliDate.toPersianDigits('$d')),
                    ))
                .toList(),
            onChanged: (v) {
              if (v != null) onChanged(selectedYear, selectedMonth, v);
            },
          ),
        ),
        const SizedBox(width: 8),
        // ماه
        Expanded(
          flex: 3,
          child: _buildDropdown<int>(
            context: context,
            isDark: isDark,
            label: 'ماه تولد',
            value: selectedMonth,
            items: List.generate(
              12,
              (i) => DropdownMenuItem(
                value: i + 1,
                child: Text(JalaliDate.monthNames[i]),
              ),
            ),
            onChanged: (m) {
              if (m != null) {
                final maxD = JalaliDate.daysInMonth(selectedYear, m);
                onChanged(selectedYear, m, validDay > maxD ? maxD : validDay);
              }
            },
          ),
        ),
        const SizedBox(width: 8),
        // سال
        Expanded(
          flex: 3,
          child: _buildDropdown<int>(
            context: context,
            isDark: isDark,
            label: 'سال (شمسی)',
            value: years.contains(selectedYear) ? selectedYear : 1375,
            items: years
                .map((y) => DropdownMenuItem(
                      value: y,
                      child: Text(JalaliDate.toPersianDigits('$y')),
                    ))
                .toList(),
            onChanged: (y) {
              if (y != null) {
                final maxD = JalaliDate.daysInMonth(y, selectedMonth);
                onChanged(y, selectedMonth, validDay > maxD ? maxD : validDay);
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown<T>({
    required BuildContext context,
    required bool isDark,
    required String label,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 4, bottom: 6),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppTheme.royalGold.withOpacity(0.35),
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              isExpanded: true,
              dropdownColor: isDark ? const Color(0xFF182340) : Colors.white,
              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppTheme.royalGold, size: 20),
              style: TextStyle(
                fontFamily: 'Vazirmatn',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : const Color(0xFF1F2430),
              ),
              items: items,
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
