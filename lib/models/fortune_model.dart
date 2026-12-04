class FortuneType {
  final String id;
  final String title;
  final String description;
  final String icon;
  final String color;

  FortuneType({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });
}

class Fortune {
  final String id;
  final String type; // birthday, coffee, hafez, etc
  final String title;
  final String content;
  final DateTime date;
  final String userBirthDate;

  Fortune({
    required this.id,
    required this.type,
    required this.title,
    required this.content,
    required this.date,
    required this.userBirthDate,
  });
}

class BirthdayFortune {
  final String month;
  final String monthName;
  final String title;
  final String description;
  final String personality;
  final String compatibility;
  final String luckyColor;
  final String luckyNumber;
  final String stone;

  BirthdayFortune({
    required this.month,
    required this.monthName,
    required this.title,
    required this.description,
    required this.personality,
    required this.compatibility,
    required this.luckyColor,
    required this.luckyNumber,
    required this.stone,
  });
}

class AnimalSign {
  final String year;
  final String animal;
  final String description;
  final String personality;
  final String compatibility;
  final String element;

  AnimalSign({
    required this.year,
    required this.animal,
    required this.description,
    required this.personality,
    required this.compatibility,
    required this.element,
  });
}

class DailyFortune {
  final String date;
  final String fortuneText;
  final String luckLevel; // 1-10
  final String advice;
  final String color;

  DailyFortune({
    required this.date,
    required this.fortuneText,
    required this.luckLevel,
    required this.advice,
    required this.color,
  });
}
