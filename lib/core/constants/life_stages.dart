// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/material.dart';

class LifeStage {
  const LifeStage({
    required this.name,
    required this.startYear,
    required this.endYear,
    required this.color,
  });

  final String name;
  final int startYear;
  final int endYear;
  final Color color;

  bool containsYear(int year) => year >= startYear && year <= endYear;
}

class LifeStages {
  static const List<LifeStage> stages = [
    LifeStage(
      name: 'Childhood',
      startYear: 0,
      endYear: 12,
      color: Color(0xFFECCBAA),
    ),
    LifeStage(
      name: 'Adolescence',
      startYear: 13,
      endYear: 19,
      color: Color(0xFFF0B7B6),
    ),
    LifeStage(
      name: 'Early Adulthood',
      startYear: 20,
      endYear: 34,
      color: Color(0xFFE69DC8),
    ),
    LifeStage(
      name: 'Middle Adulthood',
      startYear: 35,
      endYear: 49,
      color: Color(0xFFF693DD),
    ),
    LifeStage(
      name: 'Mature Adulthood',
      startYear: 50,
      endYear: 79,
      color: Color(0xFF76D7F6),
    ),
    LifeStage(
      name: 'Late Adulthood',
      startYear: 80,
      endYear: 100,
      color: Color(0xFF74E085),
    ),
  ];

  static LifeStage? stageForYear(int year) {
    for (final stage in stages) {
      if (stage.containsYear(year)) return stage;
    }
    return null;
  }
}