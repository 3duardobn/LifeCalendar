// SPDX-License-Identifier: GPL-3.0-only

import 'models/life_stats.dart';

class LifeCalculator {
  static const int weeksPerYear = 52;
  static const int lifeExpectancyYears = 100;
  static const int totalWeeks = weeksPerYear * lifeExpectancyYears;

  static LifeStats calculate(DateTime birthDate, {DateTime? now}) {
    final today = now ?? DateTime.now();
    final birth = DateTime(birthDate.year, birthDate.month, birthDate.day);
    final current = DateTime(today.year, today.month, today.day);
    final age = _completedYears(birth, current);
    var lastBirthday = DateTime(current.year, birth.month, birth.day);
    if (lastBirthday.isAfter(current)) {
      lastBirthday = DateTime(current.year - 1, birth.month, birth.day);
    }
    final weekOfYear = current.difference(lastBirthday).inDays ~/ 7 + 1;
    final row = age;
    final currentWeekIndex = row * weeksPerYear + weekOfYear;
    final weeksLived = currentWeekIndex - 1;
    final weeksRemaining = totalWeeks - weeksLived;
    final percentLived = weeksLived / totalWeeks;

    return LifeStats(
      birthDate: birth,
      weeksLived: weeksLived,
      currentWeekIndex: currentWeekIndex,
      row: row,
      weekOfYear: weekOfYear,
      weeksRemaining: weeksRemaining,
      percentLived: percentLived,
    );
  }

  static int _completedYears(DateTime birth, DateTime current) {
    var age = current.year - birth.year;
    final birthdayThisYear = DateTime(current.year, birth.month, birth.day);
    if (birthdayThisYear.isAfter(current)) {
      age--;
    }
    return age;
  }
}