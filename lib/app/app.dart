// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/theme/app_theme.dart';
import '../data/datasources/birth_date_datasource.dart';
import '../l10n/app_localizations.dart';
import '../presentation/onboarding/onboarding_screen.dart';
import '../presentation/poster/poster_screen.dart';
import '../presentation/settings/settings_screen.dart';
import '../presentation/widgets/app_frame.dart';

class CalendarOfLiferApp extends StatefulWidget {
  const CalendarOfLiferApp({super.key, required this.datasource});

  final BirthDateDatasource datasource;

  @override
  State<CalendarOfLiferApp> createState() => _CalendarOfLiferAppState();
}

class _CalendarOfLiferAppState extends State<CalendarOfLiferApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  bool _isDark = false;
  DateTime? _birthDate;
  String? _localeCode;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final saved = await widget.datasource.loadBirthDate();
    final isDark = await widget.datasource.loadThemeIsDark();
    final locale = await widget.datasource.loadLocale();
    if (mounted) {
      setState(() {
        _birthDate = saved;
        _isDark = isDark;
        _localeCode = locale;
        _loaded = true;
      });
    }
  }

  Future<void> _saveAndOpen(DateTime date) async {
    await widget.datasource.saveBirthDate(date);
    if (mounted) {
      setState(() => _birthDate = date);
    }
  }

  void _toggleTheme() {
    final next = !_isDark;
    widget.datasource.saveThemeIsDark(next);
    setState(() => _isDark = next);
  }

  void _changeLocale(String? code) {
    widget.datasource.saveLocale(code);
    setState(() => _localeCode = code);
  }

  void _openSettings() {
    _navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(
          isDark: _isDark,
          localeCode: _localeCode,
          birthDate: _birthDate,
          onChangeLocale: _changeLocale,
          onChangeBirthDate: _saveAndOpen,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Life Calendar',
      navigatorKey: _navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      locale: _localeCode == null ? null : _parseLocale(_localeCode!),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) =>
          kIsWeb ? AppFrame(child: child!) : child!,
      home: _buildHome(),
    );
  }

  Locale _parseLocale(String code) {
    final parts = code.split(RegExp(r'[_-]'));
    if (parts.length >= 2) {
      return Locale.fromSubtags(
        languageCode: parts[0],
        countryCode: parts[1],
      );
    }
    return Locale(code);
  }

  Widget _buildHome() {
    if (!_loaded) {
      return ColoredBox(
        color: _isDark
            ? AppTheme.backgroundDark
            : AppTheme.backgroundLight,
      );
    }

    final birthDate = _birthDate;
    if (birthDate != null) {
      return PosterScreen(
        birthDate: birthDate,
        isDark: _isDark,
        onToggleTheme: _toggleTheme,
        onOpenSettings: _openSettings,
      );
    }

    return OnboardingScreen(
      isDark: _isDark,
      onToggleTheme: _toggleTheme,
      onSubmitted: _saveAndOpen,
      onOpenSettings: _openSettings,
    );
  }
}