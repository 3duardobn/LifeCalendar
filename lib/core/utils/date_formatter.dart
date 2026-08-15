// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

String formatDate(BuildContext context, DateTime date) {
  final locale = Localizations.localeOf(context).languageCode;
  return DateFormat.yMd(locale).format(date);
}