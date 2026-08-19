// SPDX-License-Identifier: GPL-3.0-only

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Calendario de la Vida';

  @override
  String get onboardingIntro =>
      'Cada cuadrado es una semana de tu vida. 100 años, 5.200 semanas. Introduce tu fecha de nacimiento para ver cuántas semanas ya has vivido y cuántas te quedan.';

  @override
  String get chooseBirthDate => 'Elegir fecha de nacimiento';

  @override
  String get seeMyLife => 'Ver mi vida';

  @override
  String get changeDate => 'Cambiar fecha';

  @override
  String get toggleTheme => 'Cambiar tema';

  @override
  String get weekOfYear => 'Semana actual';

  @override
  String get rowYear => 'Año de vida';

  @override
  String get weeksLived => 'Semanas vividas';

  @override
  String get weeksRemaining => 'Por venir';

  @override
  String get percentWeeksLived => '% de la vida';

  @override
  String get birthDate => 'Nacimiento';

  @override
  String get ofLabel => 'de';

  @override
  String get settings => 'Configuración';

  @override
  String get language => 'Idioma';

  @override
  String get systemDefault => 'Predeterminado del sistema';

  @override
  String get portuguese => 'Portugués';

  @override
  String get spanish => 'Español';

  @override
  String get darkMode => 'Modo oscuro';

  @override
  String get change => 'Cambiar';

  @override
  String get settingsLicense => 'Licencia del Proyecto';

  @override
  String get settingsLicenseText =>
      'Este proyecto está licenciado bajo la GNU General Public License v2.0 (GPL-2.0).';

  @override
  String get settingsGithub => 'Repositorio en GitHub';

  @override
  String get settingsWebsite => 'Sitio web';

  @override
  String get settingsContact => 'Contacto';

  @override
  String get settingsContactSub =>
      'Preguntas, sugerencias e informes de errores';
}
