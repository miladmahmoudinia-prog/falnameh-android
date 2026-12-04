import '../utils/jalali_date.dart';

class UserProfile {
  final String name;
  final int birthYear;
  final int birthMonth;
  final int birthDay;
  final String gender; // 'female', 'male', 'unspecified'

  const UserProfile({
    required this.name,
    required this.birthYear,
    required this.birthMonth,
    required this.birthDay,
    required this.gender,
  });

  JalaliDate get birthDate => JalaliDate(birthYear, birthMonth, birthDay);

  String get displayName => name.trim().isEmpty ? 'مسافر ستارگان' : name.trim();

  Map<String, dynamic> toJson() => {
        'name': name,
        'birthYear': birthYear,
        'birthMonth': birthMonth,
        'birthDay': birthDay,
        'gender': gender,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: (json['name'] as String?) ?? '',
      birthYear: (json['birthYear'] as int?) ?? 1375,
      birthMonth: (json['birthMonth'] as int?) ?? 1,
      birthDay: (json['birthDay'] as int?) ?? 1,
      gender: (json['gender'] as String?) ?? 'unspecified',
    );
  }

  UserProfile copyWith({
    String? name,
    int? birthYear,
    int? birthMonth,
    int? birthDay,
    String? gender,
  }) {
    return UserProfile(
      name: name ?? this.name,
      birthYear: birthYear ?? this.birthYear,
      birthMonth: birthMonth ?? this.birthMonth,
      birthDay: birthDay ?? this.birthDay,
      gender: gender ?? this.gender,
    );
  }
}

class SavedFortuneItem {
  final String id;
  final String categoryTitle;
  final String title;
  final String subtitle;
  final String content;
  final String advice;
  final String createdAtJalali;

  const SavedFortuneItem({
    required this.id,
    required this.categoryTitle,
    required this.title,
    required this.subtitle,
    required this.content,
    required this.advice,
    required this.createdAtJalali,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'categoryTitle': categoryTitle,
        'title': title,
        'subtitle': subtitle,
        'content': content,
        'advice': advice,
        'createdAtJalali': createdAtJalali,
      };

  factory SavedFortuneItem.fromJson(Map<String, dynamic> json) {
    return SavedFortuneItem(
      id: json['id'] as String? ?? '',
      categoryTitle: json['categoryTitle'] as String? ?? '',
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      content: json['content'] as String? ?? '',
      advice: json['advice'] as String? ?? '',
      createdAtJalali: json['createdAtJalali'] as String? ?? '',
    );
  }
}
