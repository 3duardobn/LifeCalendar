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
    final weeksLived = current.difference(birth).inDays ~/ 7;
    final currentWeekIndex = weeksLived + 1;
    final row = (currentWeekIndex - 1) ~/ weeksPerYear;
    final weekOfYear = (currentWeekIndex - 1) % weeksPerYear + 1;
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
}