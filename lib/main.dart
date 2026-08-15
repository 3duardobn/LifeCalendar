// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/material.dart';

import 'app/app.dart';
import 'data/datasources/birth_date_datasource.dart';

void main() {
  runApp(CalendarOfLiferApp(datasource: BirthDateDatasource()));
}