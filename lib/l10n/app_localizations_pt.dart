// SPDX-License-Identifier: GPL-3.0-only

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Calendário da Vida';

  @override
  String get onboardingIntro =>
      'Cada quadrado é uma semana da sua vida. 100 anos, 5.200 semanas. Informe sua data de nascimento para ver quantas semanas você já viveu e quantas ainda restam.';

  @override
  String get chooseBirthDate => 'Escolher data de nascimento';

  @override
  String get seeMyLife => 'Ver minha vida';

  @override
  String get changeDate => 'Alterar data';

  @override
  String get toggleTheme => 'Alternar tema';

  @override
  String get weekOfYear => 'Semana do ano';

  @override
  String get rowYear => 'Fileira (ano)';

  @override
  String get weeksLived => 'Vividas';

  @override
  String get weeksRemaining => 'Restam';

  @override
  String get percentWeeksLived => '% de semanas vividas';

  @override
  String get birthDate => 'Nascimento';

  @override
  String get ofLabel => 'de';

  @override
  String get settings => 'Configurações';

  @override
  String get language => 'Idioma';

  @override
  String get systemDefault => 'Padrão do sistema';

  @override
  String get portuguese => 'Português';

  @override
  String get spanish => 'Espanhol';

  @override
  String get darkMode => 'Modo escuro';

  @override
  String get change => 'Alterar';
}
