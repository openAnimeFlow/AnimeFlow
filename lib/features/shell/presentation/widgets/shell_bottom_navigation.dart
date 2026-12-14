import 'dart:math' as math;

import 'package:anime_flow/shared/widgets/glass_capsule.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

typedef ShellBottomNavigationWidgetBuilder = Widget Function(
  BuildContext context,
  bool selected,
  Color foreground,
);

class ShellBottomNavigationItem {
  const ShellBottomNavigationItem({
    required this.semanticLabel,
    required this.iconBuilder,
    required this.labelBuilder,
  });

  final String semanticLabel;
  final ShellBottomNavigationWidgetBuilder iconBuilder;
  final ShellBottomNavigationWidgetBuilder labelBuilder;
}

class ShellBottomNavigation extends StatefulWidget {
  const ShellBottomNavigation({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  })  : assert(items.length > 0),
        assert(selectedIndex >= 0 && selectedIndex < items.length);

  final List<ShellBottomNavigationItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  State<ShellBottomNavigation> createState() => _ShellBottomNavigationState();
}

class _ShellBottomNavigationState extends State<ShellBottomNavigation> {
  final _dragOffset = ValueNotifier<double?>(null);
  int? _lastDragTargetIndex;

  void _dragToPosition(double touchX, _NavigationMetrics metrics) {
    final offset = metrics.offsetForTouch(touchX);
    final targetIndex = metrics.indexForOffset(offset);
    if (targetIndex != _lastDragTargetIndex) {
      _lastDragTargetIndex = targetIndex;
      HapticFeedback.heavyImpact();
    }
    _dragOffset.value = offset;
  }

  void _endDrag(_NavigationMetrics metrics) {
    final offset = _dragOffset.value;
    _clearDrag();
    if (offset == null) return;
    final index = metrics.indexForOffset(offset);
    if (index != widget.selectedIndex) widget.onSelected(index);
  }

  void _clearDrag() {
    _lastDragTargetIndex = null;
    _dragOffset.value = null;
  }

  void _selectTab(int index) {
    HapticFeedback.heavyImpact();
    widget.onSelected(index);
  }

  @override
  void dispose() {
    _dragOffset.dispose();
    super.dispose();
  }

  Widget _buildLayer({
    required List<ShellBottomNavigationItem> items,
    required int selectedIndex,
    required Color foreground,
    required bool interactive,
  }) {
    return Row(
      children: [
        for (var index = 0; index < items.length; index++)
          Expanded(
            child: _buildDestination(
              item: items[index],
              index: index,
              selected: index == selectedIndex,
              foreground: foreground,
              interactive: interactive,
            ),
          ),
      ],
    );
  }

  Widget _buildDestination({
    required ShellBottomNavigationItem item,
    required int index,
    required bool selected,
    required Color foreground,
    required bool interactive,
  }) {
    final content = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        item.iconBuilder(context, selected, foreground),
        Transform.translate(
          offset: const Offset(0, -2.0),
          child: item.labelBuilder(context, selected, foreground),
        ),
      ],
    );
    if (!interactive) return content;

    return Semantics(
      label: item.semanticLabel,
      button: true,
      selected: selected,
      onTap: () => _selectTab(index),
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _selectTab(index),
          child: content,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    final selectedIndex = widget.selectedIndex;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final labelStyle = theme.textTheme.labelSmall;
    final backgroundColor = NavigationBarTheme.of(context).backgroundColor ??
        colors.surfaceContainerHighest;
    final radius = BorderRadius.circular(40.0);
    final labelSize = labelStyle?.fontSize ?? 11;
    final height = math.max(
      64.0,
      52.0 + MediaQuery.textScalerOf(context).scale(labelSize),
    );
    final indicatorColor = theme.brightness == Brightness.dark
        ? Colors.white.withValues(alpha: 0.16)
        : Colors.black.withValues(alpha: 0.08);

    final mutedLayer = _buildLayer(
      items: items,
      selectedIndex: selectedIndex,
      foreground: colors.secondary,
      interactive: true,
    );
    final primaryLayer = _buildLayer(
      items: items,
      selectedIndex: selectedIndex,
      foreground: colors.primary,
      interactive: false,
    );

    return SafeArea(
      top: false,
      left: false,
      right: false,
      maintainBottomViewPadding: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420.0),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                boxShadow: [
                  BoxShadow(
                    color: colors.shadow.withValues(alpha: 0.16),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: GlassCapsule(
                color: backgroundColor.withValues(alpha: 0.78),
                borderRadius: radius,
                blurSigma: 18,
                child: SizedBox(
                  height: height,
                  child: Padding(
                    padding: const EdgeInsets.all(6.0),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final metrics = _NavigationMetrics(
                          totalWidth: constraints.maxWidth,
                          itemCount: items.length,
                          textDirection: Directionality.of(context),
                        );
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onHorizontalDragStart: (details) {
                            _lastDragTargetIndex = selectedIndex;
                            _dragToPosition(details.localPosition.dx, metrics);
                          },
                          onHorizontalDragUpdate: (details) => _dragToPosition(
                            details.localPosition.dx,
                            metrics,
                          ),
                          onHorizontalDragEnd: (_) => _endDrag(metrics),
                          onHorizontalDragCancel: _clearDrag,
                          child: ValueListenableBuilder<double?>(
                            valueListenable: _dragOffset,
                            builder: (context, dragOffset, _) {
                              final indicatorTarget = (dragOffset ??
                                      metrics.offsetForIndex(selectedIndex))
                                  .clamp(0.0, metrics.maxOffset)
                                  .toDouble();
                              final targetGeometry = _IndicatorGeometry(
                                left: metrics.physicalLeftFor(indicatorTarget),
                                width: metrics.itemWidth,
                              );
                              final animationDuration =
                                  MediaQuery.disableAnimationsOf(context)
                                      ? Duration.zero
                                      : dragOffset == null
                                          ? const Duration(milliseconds: 220)
                                          : const Duration(milliseconds: 120);
                              return TweenAnimationBuilder<_IndicatorGeometry>(
                                tween: _ElasticIndicatorTween(
                                  begin: targetGeometry,
                                  end: targetGeometry,
                                ),
                                duration: animationDuration,
                                curve: Curves.easeOutCubic,
                                builder: (context, indicator, _) {
                                  final indicatorRadius = math.min(
                                    27.0,
                                    indicator.width / 2,
                                  );
                                  return Stack(
                                    children: [
                                      Positioned(
                                        left: indicator.left,
                                        top: 0,
                                        bottom: 0,
                                        width: indicator.width,
                                        child: DecoratedBox(
                                          decoration: BoxDecoration(
                                            color: indicatorColor,
                                            borderRadius: BorderRadius.circular(
                                              indicatorRadius,
                                            ),
                                          ),
                                        ),
                                      ),
                                      mutedLayer,
                                      Positioned.fill(
                                        child: IgnorePointer(
                                          child: ExcludeSemantics(
                                            child: ClipPath(
                                              clipper: _IndicatorClipper(
                                                left: indicator.left,
                                                width: indicator.width,
                                                radius: indicatorRadius,
                                              ),
                                              child: primaryLayer,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavigationMetrics {
  const _NavigationMetrics({
    required this.totalWidth,
    required this.itemCount,
    required this.textDirection,
  }) : assert(itemCount > 0);

  final double totalWidth;
  final int itemCount;
  final TextDirection textDirection;

  double get itemWidth => totalWidth / itemCount;

  double get maxOffset => itemWidth * (itemCount - 1);

  double offsetForIndex(int index) => itemWidth * index;

  int indexForOffset(double offset) {
    return (offset / itemWidth).round().clamp(0, itemCount - 1);
  }

  double offsetForTouch(double touchX) {
    final rawOffset = textDirection == TextDirection.rtl
        ? totalWidth - touchX - itemWidth / 2
        : touchX - itemWidth / 2;
    return rawOffset.clamp(0.0, maxOffset).toDouble();
  }

  double physicalLeftFor(double offset) {
    return textDirection == TextDirection.rtl
        ? totalWidth - offset - itemWidth
        : offset;
  }
}

class _IndicatorGeometry {
  const _IndicatorGeometry({
    required this.left,
    required this.width,
  });

  final double left;
  final double width;

  double get right => left + width;

  double get center => left + width / 2;

  @override
  bool operator ==(Object other) {
    return other is _IndicatorGeometry &&
        other.left == left &&
        other.width == width;
  }

  @override
  int get hashCode => Object.hash(left, width);
}

class _ElasticIndicatorTween extends Tween<_IndicatorGeometry> {
  _ElasticIndicatorTween({super.begin, super.end});

  @override
  _IndicatorGeometry lerp(double t) {
    final begin = this.begin!;
    final end = this.end!;
    if (t == 0 || begin == end) return begin;
    if (t == 1) return end;

    final centerDelta = end.center - begin.center;
    if (centerDelta.abs() < 0.001) {
      return _IndicatorGeometry(
        left: _lerpDouble(begin.left, end.left, t),
        width: _lerpDouble(begin.width, end.width, t),
      );
    }

    final movingRight = centerDelta > 0;
    // 前缘加速、后缘减速，使胶囊在移动过程中先拉伸再回弹。
    final leadingProgress = movingRight ? _accelerate(t) : _decelerate(t);
    final trailingProgress = movingRight ? _decelerate(t) : _accelerate(t);
    final left = _lerpDouble(begin.left, end.left, leadingProgress);
    final right = _lerpDouble(begin.right, end.right, trailingProgress);

    return _IndicatorGeometry(
      left: left,
      width: right - left,
    );
  }
}

double _accelerate(double t) => 1 - math.cos(t * math.pi / 2);

double _decelerate(double t) => math.sin(t * math.pi / 2);

double _lerpDouble(double begin, double end, double t) {
  return begin + (end - begin) * t;
}

class _IndicatorClipper extends CustomClipper<Path> {
  const _IndicatorClipper({
    required this.left,
    required this.width,
    required this.radius,
  });

  final double left;
  final double width;
  final double radius;

  @override
  Path getClip(Size size) {
    return Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, 0, width, size.height),
          Radius.circular(radius),
        ),
      );
  }

  @override
  bool shouldReclip(_IndicatorClipper oldClipper) {
    return left != oldClipper.left ||
        width != oldClipper.width ||
        radius != oldClipper.radius;
  }
}
