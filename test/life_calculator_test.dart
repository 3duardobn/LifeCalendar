// SPDX-License-Identifier: GPL-3.0-only

import 'package:life_calendar/domain/life_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LifeCalculator', () {
    test('totalWeeks é 100 anos x 52 semanas', () {
      expect(LifeCalculator.totalWeeks, 5200);
    });

    test('no dia do nascimento: 0 semanas vividas, semana 1', () {
      final birth = DateTime(2000, 1, 1);
      final stats = LifeCalculator.calculate(birth, now: birth);

      expect(stats.weeksLived, 0);
      expect(stats.currentWeekIndex, 1);
      expect(stats.row, 0);
      expect(stats.weekOfYear, 1);
      expect(stats.weeksRemaining, 5200);
      expect(stats.percentLived, 0);
    });

    test('exatamente 1 ano depois: 52 semanas vividas, fileira 1', () {
      final birth = DateTime(2000, 1, 1);
      final stats = LifeCalculator.calculate(birth, now: DateTime(2001, 1, 1));

      expect(stats.weeksLived, 52);
      expect(stats.currentWeekIndex, 53);
      expect(stats.row, 1);
      expect(stats.weekOfYear, 1);
      expect(stats.weeksRemaining, 5148);
    });

    test('semana 10 de um ano novo retorna weekOfYear 10', () {
      final birth = DateTime(2000, 1, 1);
      final now = DateTime(2000, 3, 10);
      final stats = LifeCalculator.calculate(birth, now: now);

      expect(stats.weekOfYear, 10);
      expect(stats.row, 0);
    });

    test('final de ano: weekOfYear 52 e muda de fileira na virada', () {
      final birth = DateTime(2001, 1, 1);
      final endYear = LifeCalculator.calculate(birth, now: DateTime(2001, 12, 28));
      final nextYear = LifeCalculator.calculate(birth, now: DateTime(2002, 1, 1));

      expect(endYear.weeksLived, 51);
      expect(endYear.weekOfYear, 52);
      expect(endYear.row, 0);
      expect(nextYear.weeksLived, 52);
      expect(nextYear.weekOfYear, 1);
      expect(nextYear.row, 1);
    });

    test('percentLived cresce com o tempo', () {
      final birth = DateTime(1980, 1, 1);
      final at30 = LifeCalculator.calculate(birth, now: DateTime(2010, 1, 1));
      final at40 = LifeCalculator.calculate(birth, now: DateTime(2020, 1, 1));

      expect(at40.percentLived, greaterThan(at30.percentLived));
    });

    test('ignora a hora do dia nos cálculos', () {
      final birth = DateTime(2000, 6, 15, 23, 59);
      final nowMorning = DateTime(2000, 6, 22, 0, 1);
      final nowNight = DateTime(2000, 6, 22, 23, 59);

      final a = LifeCalculator.calculate(birth, now: nowMorning);
      final b = LifeCalculator.calculate(birth, now: nowNight);

      expect(a.weeksLived, b.weeksLived);
    });
  });
}