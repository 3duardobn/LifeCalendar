// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_formatter.dart';
import '../../domain/life_calculator.dart';
import '../../domain/models/life_stats.dart';
import '../../l10n/app_localizations.dart';

class StatusPanel extends StatefulWidget {
  const StatusPanel({super.key, required this.stats, required this.isDark});

  final LifeStats stats;
  final bool isDark;

  @override
  State<StatusPanel> createState() => _StatusPanelState();
}

class _StatusPanelState extends State<StatusPanel> {
  static const double minChildSize = 0.12;
  static const double maxChildSize = 0.56;
  static const List<double> snapSizes = [minChildSize, maxChildSize];
  static const double _extentEpsilon = 0.001;

  final DraggableScrollableController _sheetController =
      DraggableScrollableController();
  ScrollController? _listController;
  double _totalHeight = 0;

  @override
  void dispose() {
    _sheetController.dispose();
    super.dispose();
  }

  bool get _listAtTop {
    final list = _listController;
    return list == null || !list.hasClients || list.offset <= 0;
  }

  void _handlePointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    if (!_sheetController.isAttached || _totalHeight <= 0) return;
    final dy = event.scrollDelta.dy;
    final size = _sheetController.size;
    final bool intercept;
    if (dy < 0) {
      intercept = size < maxChildSize - _extentEpsilon;
    } else {
      intercept = size > minChildSize + _extentEpsilon && _listAtTop;
    }
    if (!intercept) return;
    final delta = -dy / _totalHeight * 2;
    final target =
        (_sheetController.size + delta).clamp(minChildSize, maxChildSize);
    _sheetController.animateTo(
      target,
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        dragDevices: const {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
          PointerDeviceKind.stylus,
          PointerDeviceKind.invertedStylus,
          PointerDeviceKind.trackpad,
        },
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          _totalHeight = constraints.maxHeight;
          return DraggableScrollableSheet(
            controller: _sheetController,
            initialChildSize: minChildSize,
            minChildSize: minChildSize,
            maxChildSize: maxChildSize,
            snap: true,
            snapSizes: snapSizes,
            builder: (context, scrollController) {
              _listController = scrollController;
              return Container(
                decoration: BoxDecoration(
                  color: widget.isDark
                      ? const Color(0xFF121212)
                      : const Color(0xFFFAFAFA),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                  border: Border(
                    top: BorderSide(
                      color: widget.isDark ? Colors.white24 : Colors.black12,
                      width: 0.5,
                    ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 8,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  controller: scrollController,
                  physics: const ClampingScrollPhysics(),
                  child: Listener(
                    behavior: HitTestBehavior.opaque,
                    onPointerSignal: _handlePointerSignal,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _DragHandle(isDark: widget.isDark),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                          child: _StatsContent(
                            stats: widget.stats,
                            isDark: widget.isDark,
                          ),
                        ),
                        SizedBox(
                          height: MediaQuery.paddingOf(context).bottom,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _DragHandle extends StatelessWidget {
  const _DragHandle({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      alignment: Alignment.center,
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: isDark ? Colors.white38 : Colors.black26,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class _StatsContent extends StatelessWidget {
  const _StatsContent({required this.stats, required this.isDark});

  final LifeStats stats;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final percent = (stats.percentLived * 100).clamp(0, 100).toDouble();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ProgressHeader(
          percent: percent,
          isDark: isDark,
        ),
        const SizedBox(height: 14),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _Metric(
                  icon: Icons.event,
                  label: l10n.weekOfYear,
                  value: '${stats.weekOfYear} ${l10n.ofLabel} ${LifeCalculator.weeksPerYear}',
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Metric(
                  icon: Icons.grid_view_rounded,
                  label: l10n.rowYear,
                  value: '${stats.row + 1} ${l10n.ofLabel} ${LifeCalculator.lifeExpectancyYears}',
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Metric(
                  icon: Icons.check_circle_outline,
                  label: l10n.weeksLived,
                  value: '${stats.weeksLived}',
                  isDark: isDark,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _Metric(
                  icon: Icons.hourglass_empty,
                  label: l10n.weeksRemaining,
                  value: '${stats.weeksRemaining}',
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Metric(
                  icon: Icons.cake_outlined,
                  label: l10n.birthDate,
                  value: formatDate(context, stats.birthDate),
                  isDark: isDark,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({
    required this.percent,
    required this.isDark,
  });

  final double percent;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.weeksLived,
          style: TextStyle(
            color: isDark ? Colors.white70 : Colors.black54,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: percent / 100,
            minHeight: 8,
            backgroundColor: isDark ? Colors.white12 : Colors.black12,
            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.accent),
          ),
        ),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.icon,
    required this.label,
    required this.value,
    required this.isDark,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.black12,
          width: 0.5,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 20,
            color: isDark ? Colors.white70 : Colors.black54,
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDark ? Colors.white54 : Colors.black45,
                fontSize: 10.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}