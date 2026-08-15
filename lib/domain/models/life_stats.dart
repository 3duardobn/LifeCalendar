// SPDX-License-Identifier: GPL-3.0-only

class LifeStats {
  const LifeStats({
    required this.birthDate,
    required this.weeksLived,
    required this.currentWeekIndex,
    required this.row,
    required this.weekOfYear,
    required this.weeksRemaining,
    required this.percentLived,
  });

  final DateTime birthDate;
  final int weeksLived;
  final int currentWeekIndex;
  final int row;
  final int weekOfYear;
  final int weeksRemaining;
  final double percentLived;

  @override
  String toString() =>
      'LifeStats(weeksLived: $weeksLived, row: $row, weekOfYear: $weekOfYear, '
      'weeksRemaining: $weeksRemaining, percentLived: ${percentLived.toStringAsFixed(2)})';
}