// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_calendar/presentation/widgets/poster_viewer.dart';

void main() {
  testWidgets('debug zoom out', (tester) async {
    const viewport = Size(400, 300);
    final controller = TransformationController();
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
                child: Container(color: Colors.red),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final pointer = TestPointer(1, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(pointer.hover(const Offset(200, 150)));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    for (var i = 0; i < 5; i++) {
      await tester.sendEventToBinding(pointer.scroll(const Offset(0, 20)));
      await tester.pump();
      final t = controller.value.getTranslation();
      debugPrint('iter $i: ctrl=${HardwareKeyboard.instance.isControlPressed} '
          'scale=${controller.value.getMaxScaleOnAxis()} '
          'tx=${t.x.toStringAsFixed(1)} ty=${t.y.toStringAsFixed(1)}');
    }
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  });
}
