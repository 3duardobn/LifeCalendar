// SPDX-License-Identifier: GPL-3.0-only

import 'package:shared_preferences/shared_preferences.dart';

class BirthDateDatasource {
  static const String _birthDateKey = 'birth_date';
  static const String _isDarkKey = 'is_dark';
  static const String _localeKey = 'locale';

  Future<DateTime?> loadBirthDate() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_birthDateKey);
    if (value == null) return null;
    return DateTime.tryParse(value);
  }

  Future<void> saveBirthDate(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _birthDateKey,
      DateTime(date.year, date.month, date.day).toIso8601String(),
    );
  }

  Future<void> clearBirthDate() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_birthDateKey);
  }

  Future<bool> loadThemeIsDark() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isDarkKey) ?? false;
  }

  Future<void> saveThemeIsDark(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isDarkKey, isDark);
  }

  Future<String?> loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_localeKey);
  }

  Future<void> saveLocale(String? localeCode) async {
    final prefs = await SharedPreferences.getInstance();
    if (localeCode == null) {
      await prefs.remove(_localeKey);
    } else {
      await prefs.setString(_localeKey, localeCode);
    }
  }
}