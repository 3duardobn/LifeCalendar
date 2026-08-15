// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter_test/flutter_test.dart';

import 'package:life_calendar/app/app.dart';
import 'package:life_calendar/data/datasources/birth_date_datasource.dart';

void main() {
  testWidgets('app renders onboarding screen', (tester) async {
    await tester.pumpWidget(
      CalendarOfLiferApp(datasource: _FakeDatasource()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Life Calendar'), findsOneWidget);
    expect(find.text('Choose your date of birth'), findsOneWidget);
  });
}

class _FakeDatasource implements BirthDateDatasource {
  @override
  Future<DateTime?> loadBirthDate() async => null;

  @override
  Future<void> saveBirthDate(DateTime date) async {}

  @override
  Future<void> clearBirthDate() async {}

  @override
  Future<bool> loadThemeIsDark() async => false;

  @override
  Future<void> saveThemeIsDark(bool isDark) async {}

  @override
  Future<String?> loadLocale() async => null;

  @override
  Future<void> saveLocale(String? localeCode) async {}
}