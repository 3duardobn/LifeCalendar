// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

String formatDate(BuildContext context, DateTime date) {
  final locale = Localizations.localeOf(context).languageCode;
  return DateFormat.yMd(locale).format(date);
}

class DateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final capped = digits.length > 8 ? digits.substring(0, 8) : digits;
    final buffer = StringBuffer();
    for (int i = 0; i < capped.length; i++) {
      if (i == 2 || i == 4) buffer.write('/');
      buffer.write(capped[i]);
    }
    final text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

String maskedDate(DateTime date, String locale) {
  final dayFirst = locale != 'en';
  final first = dayFirst ? date.day : date.month;
  final second = dayFirst ? date.month : date.day;
  String pad(int n) => n.toString().padLeft(2, '0');
  return '${pad(first)}/${pad(second)}/${date.year}';
}

DateTime? tryParseManualDate(String input, String locale) {
  final digits = input.replaceAll(RegExp(r'\D'), '');
  if (digits.length != 8) return null;
  final dayFirst = locale != 'en';
  final first = int.tryParse(digits.substring(0, 2)) ?? 0;
  final second = int.tryParse(digits.substring(2, 4)) ?? 0;
  final year = int.tryParse(digits.substring(4, 8));
  if (year == null) return null;
  final day = dayFirst ? first : second;
  final month = dayFirst ? second : first;
  if (month < 1 || month > 12) return null;
  if (day < 1 || day > 31) return null;
  final date = DateTime(year, month, day);
  if (date.month != month || date.day != day) return null;
  final now = DateTime.now();
  if (date.isAfter(now)) return null;
  if (year < 1900) return null;
  return date;
}
