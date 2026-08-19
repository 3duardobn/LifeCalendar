// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/life_calculator.dart';
import '../../domain/models/life_stats.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/status_panel.dart';
import 'poster_painter.dart';

class PosterScreen extends StatefulWidget {
  const PosterScreen({
    super.key,
    required this.birthDate,
    required this.isDark,
    required this.onToggleTheme,
    required this.onOpenSettings,
  });

  final DateTime birthDate;
  final bool isDark;
  final VoidCallback onToggleTheme;
  final VoidCallback onOpenSettings;

  @override
  State<PosterScreen> createState() => _PosterScreenState();
}

class _PosterScreenState extends State<PosterScreen> {
  late LifeStats _stats;
  double _panelExtent = 0.12;
  final TransformationController _transformationController =
      TransformationController();
  double? _fittedWidth;

  @override
  void initState() {
    super.initState();
    _stats = LifeCalculator.calculate(widget.birthDate);
  }

  @override
  void didUpdateWidget(covariant PosterScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.birthDate != widget.birthDate) {
      _stats = LifeCalculator.calculate(widget.birthDate);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _transformationController.dispose();
    super.dispose();
  }

  Timer? _timer;

  void _refresh() {
    final updated = LifeCalculator.calculate(widget.birthDate);
    if (updated.currentWeekIndex != _stats.currentWeekIndex) {
      setState(() => _stats = updated);
    }
  }

  void _fitToWidth(double width) {
    if (_fittedWidth == width) return;
    _fittedWidth = width;
    final scale = width / PosterPainter.getSize().width;
    final matrix = Matrix4.identity();
    matrix.scaleByDouble(scale, scale, 1, 1);
    _transformationController.value = matrix;
  }

  @override
  Widget build(BuildContext context) {
    _timer ??= Timer.periodic(const Duration(minutes: 5), (_) => _refresh());

    final l10n = AppLocalizations.of(context);
    final posterSize = PosterPainter.getSize();
    final toolbarColor =
        widget.isDark ? AppTheme.backgroundDark : AppTheme.backgroundLight;
    final fgColor = widget.isDark ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: toolbarColor,
      appBar: AppBar(
        backgroundColor: toolbarColor,
        foregroundColor: fgColor,
        elevation: 0,
        title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(l10n.appTitle),
        ),
        actions: [
          IconButton(
            icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
            tooltip: l10n.toggleTheme,
            onPressed: widget.onToggleTheme,
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: l10n.settings,
            onPressed: widget.onOpenSettings,
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final drawerHeight = constraints.maxHeight * _panelExtent;
          _fitToWidth(constraints.maxWidth);
          return Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                bottom: drawerHeight,
                child: InteractiveViewer(
                  constrained: false,
                  minScale: 0.1,
                  maxScale: 50,
                  alignment: Alignment.topLeft,
                  transformationController: _transformationController,
                  child: SizedBox(
                    width: posterSize.width,
                    height: posterSize.height,
                    child: CustomPaint(
                      painter: PosterPainter(
                        stats: _stats,
                        isDark: widget.isDark,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: NotificationListener<DraggableScrollableNotification>(
                  onNotification: (notification) {
                    if (notification.extent != _panelExtent) {
                      setState(() => _panelExtent = notification.extent);
                    }
                    return false;
                  },
                  child: StatusPanel(stats: _stats, isDark: widget.isDark),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}