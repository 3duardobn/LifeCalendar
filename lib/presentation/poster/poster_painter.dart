// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/life_calculator.dart';
import '../../domain/models/life_stats.dart';

class PosterPainter extends CustomPainter {
  PosterPainter({
    required this.stats,
    required this.isDark,
  });

  final LifeStats stats;
  final bool isDark;

  static const double _dotRadius = 2.2;
  static const double _dotPadding = 1.2;
  static const double _step = (_dotRadius + _dotPadding) * 2;

  @override
  void paint(Canvas canvas, Size size) {
    final futureColor =
        isDark ? AppTheme.dotFutureDark : AppTheme.dotFutureLight;
    final filledColor = isDark ? AppTheme.dotFilledDark : AppTheme.dotFilledLight;
    final accentColor = AppTheme.accent;

    final fillPaint = Paint()..color = filledColor;
    final futurePaint = Paint()
      ..color = futureColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    final accentRingPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    for (int weekIndex = 0; weekIndex < LifeCalculator.totalWeeks; weekIndex++) {
      final row = weekIndex ~/ LifeCalculator.weeksPerYear;
      final column = weekIndex % LifeCalculator.weeksPerYear;
      final center = Offset(
        _step * column + _step / 2,
        _step * row + _step / 2,
      );

      final isCurrent = weekIndex == stats.currentWeekIndex - 1;
      if (isCurrent) {
        canvas.drawCircle(center, _dotRadius + 2, accentRingPaint);
        canvas.drawCircle(center, _dotRadius, fillPaint);
        continue;
      }

      if (weekIndex < stats.weeksLived) {
        canvas.drawCircle(center, _dotRadius, fillPaint);
      } else {
        canvas.drawCircle(center, _dotRadius, futurePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant PosterPainter oldDelegate) {
    return oldDelegate.stats.currentWeekIndex != stats.currentWeekIndex ||
        oldDelegate.isDark != isDark;
  }

  static Size getSize({double scale = 1}) {
    final width = LifeCalculator.weeksPerYear * _step;
    final height = LifeCalculator.lifeExpectancyYears * _step;
    return Size(width * scale, height * scale);
  }
}