// SPDX-License-Identifier: GPL-3.0-only

import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_calendar/domain/models/life_stats.dart';
import 'package:life_calendar/l10n/app_localizations.dart';
import 'package:life_calendar/presentation/widgets/poster_viewer.dart';
import 'package:life_calendar/presentation/widgets/status_panel.dart';

LifeStats fakeStats() {
  return LifeStats(
    birthDate: DateTime(1994, 5, 12),
    weeksLived: 1689,
    currentWeekIndex: 1690,
    row: 32,
    weekOfYear: 26,
    weeksRemaining: 3510,
    percentLived: 0.325,
  );
}

void main() {
  group('PosterViewer', () {
    const viewport = Size(400, 300);

    Future<void> pumpViewer(
      WidgetTester tester, {
      required TransformationController controller,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox.fromSize(
                size: viewport,
                child: PosterViewer(
                  controller: controller,
                  viewportSize: viewport,
                  childSize: const Size(2000, 3800),
                  minScale: 0.1,
                  maxScale: 50,
                  child: Container(color: Colors.red),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('roda do mouse faz pan vertical', (tester) async {
      final controller = TransformationController();
      await pumpViewer(tester, controller: controller);

      expect(controller.value.getTranslation().y, 0.0);

      final pointer = TestPointer(1, PointerDeviceKind.mouse);
      await tester.sendEventToBinding(pointer.hover(const Offset(200, 150)));
      await tester.sendEventToBinding(pointer.scroll(const Offset(0, 20)));
      await tester.pumpAndSettle();

      expect(controller.value.getTranslation().y, lessThan(0.0));
    });

    testWidgets('pan pela roda respeita os limites do pôster', (tester) async {
      final controller = TransformationController();
      await pumpViewer(tester, controller: controller);

      final scale = controller.value.getMaxScaleOnAxis();
      final maxUp = -(3800 * scale - viewport.height);

      final pointer = TestPointer(1, PointerDeviceKind.mouse);
      await tester.sendEventToBinding(pointer.hover(const Offset(200, 150)));
      for (var i = 0; i < 50; i++) {
        await tester.sendEventToBinding(pointer.scroll(const Offset(0, 60)));
        await tester.pumpAndSettle();
      }

      expect(controller.value.getTranslation().y, closeTo(maxUp, 1.0));
    });

    testWidgets('ctrl + roda do mouse dá zoom', (tester) async {
      final controller = TransformationController();
      await pumpViewer(tester, controller: controller);

      final before = controller.value.getMaxScaleOnAxis();

      final pointer = TestPointer(1, PointerDeviceKind.mouse);
      await tester.sendEventToBinding(pointer.hover(const Offset(200, 150)));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendEventToBinding(pointer.scroll(const Offset(0, -20)));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();

      expect(controller.value.getMaxScaleOnAxis(), greaterThan(before));
    });

    testWidgets('zoom out pelo ctrl + roda não passa do limite mobile',
        (tester) async {
      final controller = TransformationController();
      await pumpViewer(tester, controller: controller);

      const viewport = Size(400, 300);
      final floor =
          math.max(viewport.width / 2000, viewport.height / 3800);

      final pointer = TestPointer(1, PointerDeviceKind.mouse);
      await tester.sendEventToBinding(pointer.hover(const Offset(200, 150)));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      for (var i = 0; i < 40; i++) {
        await tester.sendEventToBinding(pointer.scroll(const Offset(0, 20)));
        await tester.pumpAndSettle();
      }
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();

      expect(controller.value.getMaxScaleOnAxis(), closeTo(floor, 0.001));
      expect(controller.value.getTranslation().x, 0.0);
    });

    testWidgets('arrastar com touch faz pan', (tester) async {
      final controller = TransformationController();
      await pumpViewer(tester, controller: controller);

      final gesture = await tester.startGesture(const Offset(200, 150));
      await gesture.moveBy(const Offset(0, -80));
      await gesture.moveBy(const Offset(30, 40));
      await tester.pumpAndSettle();
      await gesture.up();
      await tester.pumpAndSettle();

      final t = controller.value.getTranslation();
      expect(t.x, greaterThan(-400));
      expect(t.y, lessThan(0.0));
    });
  });

  group('StatusPanel', () {
    testWidgets('arrastar com o mouse expande a gaveta', (tester) async {
      double? lastExtent;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(
            body: NotificationListener<DraggableScrollableNotification>(
              onNotification: (notification) {
                lastExtent = notification.extent;
                return false;
              },
              child: SizedBox.expand(
                child: StatusPanel(stats: fakeStats(), isDark: false),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final sheetFinder = find.byType(DraggableScrollableSheet);
      final gesture = await tester.startGesture(
        tester.getBottomRight(sheetFinder) - const Offset(100, 10),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump(kLongPressTimeout);
      await gesture.moveBy(const Offset(0, -250));
      await tester.pumpAndSettle();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(lastExtent, isNotNull);
      expect(lastExtent!, greaterThan(0.3));
    });

    testWidgets('roda para cima sobre a gaveta recolhida levanta ela',
        (tester) async {
      double? lastExtent;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(
            body: NotificationListener<DraggableScrollableNotification>(
              onNotification: (notification) {
                lastExtent = notification.extent;
                return false;
              },
              child: SizedBox.expand(
                child: StatusPanel(stats: fakeStats(), isDark: false),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final pointer = TestPointer(1, PointerDeviceKind.mouse);
      await tester.sendEventToBinding(pointer.hover(const Offset(200, 570)));
      for (var i = 0; i < 12; i++) {
        await tester.sendEventToBinding(pointer.scroll(const Offset(0, -20)));
        await tester.pumpAndSettle();
      }

      expect(lastExtent, isNotNull);
      expect(lastExtent!, greaterThan(0.3));
    });

    testWidgets('roda para baixo sobre a gaveta expandida no topo recolhe ela',
        (tester) async {
      double? lastExtent;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(
            body: NotificationListener<DraggableScrollableNotification>(
              onNotification: (notification) {
                lastExtent = notification.extent;
                return false;
              },
              child: SizedBox.expand(
                child: StatusPanel(stats: fakeStats(), isDark: false),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final sheetFinder = find.byType(DraggableScrollableSheet);
      final gesture = await tester.startGesture(
        tester.getBottomRight(sheetFinder) - const Offset(100, 10),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump(kLongPressTimeout);
      await gesture.moveBy(const Offset(0, -250));
      await tester.pumpAndSettle();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(lastExtent, isNotNull);
      expect(lastExtent!, greaterThan(0.4));

      final pointer = TestPointer(1, PointerDeviceKind.mouse);
      await tester.sendEventToBinding(pointer.hover(const Offset(200, 300)));
      for (var i = 0; i < 15; i++) {
        await tester.sendEventToBinding(pointer.scroll(const Offset(0, 20)));
        await tester.pumpAndSettle();
      }

      expect(lastExtent, closeTo(0.12, 0.02));
    });
  });
}
