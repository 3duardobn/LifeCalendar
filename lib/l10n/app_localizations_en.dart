// SPDX-License-Identifier: GPL-3.0-only

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Life Calendar';

  @override
  String get onboardingIntro =>
      'Every square is one week of your life. 100 years, 5,200 weeks. Enter your date of birth to see how many weeks you have already lived and how many remain.';

  @override
  String get chooseBirthDate => 'Choose your date of birth';

  @override
  String get seeMyLife => 'See my life';

  @override
  String get changeDate => 'Change date';

  @override
  String get toggleTheme => 'Toggle theme';

  @override
  String get weekOfYear => 'Week of the year';

  @override
  String get rowYear => 'Row (year)';

  @override
  String get weeksLived => 'Lived';

  @override
  String get weeksRemaining => 'Remaining';

  @override
  String get percentWeeksLived => '% of weeks lived';

  @override
  String get birthDate => 'Birth date';

  @override
  String get ofLabel => 'of';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get systemDefault => 'System default';

  @override
  String get portuguese => 'Portuguese';

  @override
  String get spanish => 'Spanish';

  @override
  String get darkMode => 'Dark mode';

  @override
  String get change => 'Change';
}
