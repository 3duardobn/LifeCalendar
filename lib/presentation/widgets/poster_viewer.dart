// SPDX-License-Identifier: GPL-3.0-only

import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PosterViewer extends StatefulWidget {
  const PosterViewer({
    super.key,
    required this.controller,
    required this.viewportSize,
    required this.childSize,
    required this.child,
    this.minScale = 0.1,
    this.maxScale = 50,
  });

  final TransformationController controller;
  final Size viewportSize;
  final Size childSize;
  final Widget child;
  final double minScale;
  final double maxScale;

  @override
  State<PosterViewer> createState() => _PosterViewerState();
}

class _PosterViewerState extends State<PosterViewer> {
  static const double _wheelPanFactor = 3.0;
  static const double _wheelZoomDivisor = 200.0;

  Matrix4? _gestureStartMatrix;
  Offset? _startScene;

  @override
  void didUpdateWidget(covariant PosterViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.viewportSize != widget.viewportSize) {
      final scale = _currentScale(widget.controller.value);
      widget.controller.value =
          _clampTranslation(_normalize(widget.controller.value), scale);
    }
  }

  double _matrixScale(Matrix4 m) => m.getMaxScaleOnAxis();

  double get _minCoverScale => math.max(
        widget.viewportSize.width / widget.childSize.width,
        widget.viewportSize.height / widget.childSize.height,
      );

  double get _effectiveMinScale =>
      math.max(widget.minScale, _minCoverScale);

  Offset _toScene(Matrix4 m, Offset local) {
    final inverse = Matrix4.inverted(m);
    return MatrixUtils.transformPoint(inverse, local);
  }

  Matrix4 _compose(Offset focal, Offset scene, double scale) {
    return Matrix4.identity()
      ..translateByDouble(focal.dx - scene.dx * scale, focal.dy - scene.dy * scale, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1);
  }

  double _currentScale(Matrix4 m) =>
      m.getMaxScaleOnAxis().clamp(_effectiveMinScale, widget.maxScale);

  Matrix4 _normalize(Matrix4 raw) {
    final t = raw.getTranslation();
    final s = _matrixScale(raw);
    return Matrix4.identity()
      ..translateByDouble(t.x, t.y, 0, 1)
      ..scaleByDouble(s, s, 1, 1);
  }

  Matrix4 _clampTranslation(Matrix4 normalized, double scale) {
    final scaledW = widget.childSize.width * scale;
    final scaledH = widget.childSize.height * scale;
    final v = widget.viewportSize;
    final tx = _clampAxis(normalized.getTranslation().x, scaledW, v.width);
    final ty = _clampAxis(normalized.getTranslation().y, scaledH, v.height);
    return Matrix4.identity()
      ..translateByDouble(tx, ty, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1);
  }

  double _clampAxis(double value, double scaled, double viewport) {
    if (scaled <= viewport) return 0;
    return value.clamp(viewport - scaled, 0.0);
  }

  void _onScaleStart(ScaleStartDetails details) {
    _gestureStartMatrix = widget.controller.value.clone();
    _startScene = _toScene(_gestureStartMatrix!, details.localFocalPoint);
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    final startMatrix = _gestureStartMatrix;
    final scene = _startScene;
    if (startMatrix == null || scene == null) return;
    final startScale = _matrixScale(startMatrix);
    final targetScale =
        (startScale * (details.scale <= 0 ? 1 : details.scale))
            .clamp(_effectiveMinScale, widget.maxScale);
    final matrix = _compose(details.localFocalPoint, scene, targetScale);
    widget.controller.value = _clampTranslation(_normalize(matrix), targetScale);
  }

  void _onScaleEnd(ScaleEndDetails details) {
    _gestureStartMatrix = null;
    _startScene = null;
  }

  void _panBy(Offset delta) {
    final scale = _currentScale(widget.controller.value);
    final normalized = _normalize(widget.controller.value);
    final t = normalized.getTranslation();
    final moved = Matrix4.identity()
      ..translateByDouble(t.x - delta.dx, t.y - delta.dy, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1);
    widget.controller.value = _clampTranslation(moved, scale);
  }

  void _zoomAt(Offset localFocal, double scaleChange) {
    final current = _currentScale(widget.controller.value);
    final target = (current * scaleChange)
        .clamp(_effectiveMinScale, widget.maxScale);
    assert(() {
      debugPrint('zoomAt: focal=$localFocal ch=$scaleChange '
          'cur=$current tgt=$target floor=$_effectiveMinScale');
      return true;
    }());
    final normalized = _normalize(widget.controller.value);
    final scene = _toScene(normalized, localFocal);
    final matrix = _compose(localFocal, scene, target);
    final result = _clampTranslation(_normalize(matrix), target);
    assert(() {
      debugPrint('zoomAt result: ${result.getMaxScaleOnAxis()} '
          't=${result.getTranslation()}');
      return true;
    }());
    widget.controller.value = result;
  }

  void _handlePointerSignal(PointerSignalEvent event) {
    assert(() {
      debugPrint('SIGNAL $event');
      return true;
    }());
    if (event is PointerScrollEvent) {
      assert(() {
        debugPrint('BRANCH kind=${event.kind} dy=${event.scrollDelta.dy}');
        return true;
      }());
      if (event.kind == PointerDeviceKind.trackpad) {
        _panBy(event.scrollDelta);
        return;
      }
      if (event.scrollDelta.dy == 0 && event.scrollDelta.dx == 0) return;
      if (HardwareKeyboard.instance.isControlPressed ||
          HardwareKeyboard.instance.isMetaPressed) {
        assert(() {
          debugPrint('ZOOM branch dy=${event.scrollDelta.dy}');
          return true;
        }());
        _zoomAt(event.localPosition, math.exp(-event.scrollDelta.dy / _wheelZoomDivisor));
        return;
      }
      assert(() {
        debugPrint('PAN branch');
        return true;
      }());
      _panBy(Offset(event.scrollDelta.dx, event.scrollDelta.dy) * _wheelPanFactor);
    } else if (event is PointerScaleEvent) {
      _zoomAt(event.localPosition, event.scale);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerSignal: _handlePointerSignal,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onScaleStart: _onScaleStart,
          onScaleUpdate: _onScaleUpdate,
          onScaleEnd: _onScaleEnd,
          child: ListenableBuilder(
            listenable: widget.controller,
            builder: (context, _) => Transform(
              transform: widget.controller.value,
              child: SizedBox(
                width: widget.childSize.width,
                height: widget.childSize.height,
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
