import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:savoryx/core/theme/clay_chart_painter.dart';
import 'package:savoryx/core/theme/clay_colors.dart';
import 'package:savoryx/core/theme/clay_typography.dart';
import 'package:savoryx/core/utils/chart_angle_calculator.dart';
import 'package:savoryx/core/utils/constants.dart';
import 'package:savoryx/core/utils/currency_formatter.dart';

/// Immutable segment descriptor fed into [ClayDonutChart] using integer minor units.
@immutable
class ClayDonutSegment extends Equatable {
  const ClayDonutSegment({
    required this.id,
    required this.label,
    required this.amountMinorUnits,
    required this.color,
    this.specularColor,
    this.shadowColor,
  });

  final String id;
  final String label;
  final int amountMinorUnits;
  final Color color;
  final Color? specularColor;
  final Color? shadowColor;

  @override
  List<Object?> get props => <Object?>[
        id,
        label,
        amountMinorUnits,
        color,
        specularColor,
        shadowColor,
      ];
}

/// Pure CustomPainter rendering a tactile 3D Claymorphism donut chart.
class ClayDonutChartPainter extends ClayChartPainter {
  ClayDonutChartPainter({
    required super.config,
    required this.segments,
    this.selectedIndex,
    this.popOutOffset = 0.0,
    this.maxPopOutOffset = 8.0,
    this.dividerColor,
  }) : angleSegments = ChartAngleCalculator.computeSegments(
          segments.map((ClayDonutSegment s) => s.amountMinorUnits).toList(),
        );

  final List<ClayDonutSegment> segments;
  final List<ChartAngleSegment> angleSegments;
  final int? selectedIndex;
  final double popOutOffset;
  final double maxPopOutOffset;
  final Color? dividerColor;

  @override
  void paint(Canvas canvas, Size size) {
    final double minDim = math.min(size.width, size.height);
    if (minDim <= config.strokeWidth + 16.0) {
      return;
    }

    final Offset center = Offset(size.width / 2.0, size.height / 2.0);
    // Reserve radial margin so shadows and animated pop-out segments never clip.
    final double outerInset =
        (config.strokeWidth / 2.0) + maxPopOutOffset + 8.0;
    final double radius = (minDim / 2.0) - outerInset;
    if (radius <= 0) {
      return;
    }

    final Rect baseRect = Rect.fromCircle(center: center, radius: radius);

    if (angleSegments.isEmpty) {
      drawSoftShadowArc(
        canvas: canvas,
        arcRect: baseRect,
        startRadians: 0.0,
        sweepRadians: 2.0 * math.pi,
        strokeWidth: config.strokeWidth,
      );
      drawClayArcWithSpecular(
        canvas: canvas,
        arcRect: baseRect,
        startRadians: 0.0,
        sweepRadians: 2.0 * math.pi,
        strokeWidth: config.strokeWidth,
        fillColor: config.trackColor,
      );
      return;
    }

    // Pass 1: Ambient soft drop shadows underneath every donut segment.
    for (int i = 0; i < angleSegments.length; i++) {
      final ChartAngleSegment slice = angleSegments[i];
      if (slice.sweepMillidegrees <= 0) {
        continue;
      }
      final Rect targetRect = _rectForSegment(baseRect, slice, i);
      drawSoftShadowArc(
        canvas: canvas,
        arcRect: targetRect,
        startRadians: slice.startRadians,
        sweepRadians: slice.sweepRadians,
        strokeWidth: config.strokeWidth,
        color: segments[i].shadowColor,
      );
    }

    // Pass 2: Main 3D Clay arcs with top-left specular bevel highlights.
    for (int i = 0; i < angleSegments.length; i++) {
      final ChartAngleSegment slice = angleSegments[i];
      if (slice.sweepMillidegrees <= 0) {
        continue;
      }
      final Rect targetRect = _rectForSegment(baseRect, slice, i);
      final ClayDonutSegment segment = segments[i];
      drawClayArcWithSpecular(
        canvas: canvas,
        arcRect: targetRect,
        startRadians: slice.startRadians,
        sweepRadians: slice.sweepRadians,
        strokeWidth: config.strokeWidth,
        fillColor: segment.color,
        specularColor: segment.specularColor,
      );
    }

    // Pass 3: Subtle crisp segment seam lines when displaying multiple positive slices.
    if (angleSegments.length > 1) {
      if (dividerColor case final Color seamColor) {
        final Paint seamPaint = Paint()
          ..color = seamColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5;

        final double innerR = radius - (config.strokeWidth / 2.0);
        final double outerR = radius + (config.strokeWidth / 2.0);
        for (int i = 0; i < angleSegments.length; i++) {
          final ChartAngleSegment slice = angleSegments[i];
          if (slice.sweepMillidegrees <= 0) {
            continue;
          }
          final Offset seamCenter = _centerOffsetForSegment(slice, i);
          final double angle = slice.startRadians;
          final Offset p1 = Offset(
            center.dx + seamCenter.dx + innerR * math.cos(angle),
            center.dy + seamCenter.dy + innerR * math.sin(angle),
          );
          final Offset p2 = Offset(
            center.dx + seamCenter.dx + outerR * math.cos(angle),
            center.dy + seamCenter.dy + outerR * math.sin(angle),
          );
          canvas.drawLine(p1, p2, seamPaint);
        }
      }
    }
  }

  Rect _rectForSegment(Rect baseRect, ChartAngleSegment slice, int index) {
    final Offset offset = _centerOffsetForSegment(slice, index);
    return offset == Offset.zero ? baseRect : baseRect.shift(offset);
  }

  Offset _centerOffsetForSegment(ChartAngleSegment slice, int index) {
    if (selectedIndex != index || popOutOffset <= 0.0) {
      return Offset.zero;
    }
    final int midMillidegrees =
        slice.startMillidegrees + (slice.sweepMillidegrees ~/ 2);
    final double midRadians = ChartAngleSegment.toRadians(midMillidegrees);
    return Offset(
      popOutOffset * math.cos(midRadians),
      popOutOffset * math.sin(midRadians),
    );
  }

  @override
  bool shouldRepaint(covariant ClayDonutChartPainter oldDelegate) {
    return oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.popOutOffset != popOutOffset ||
        oldDelegate.maxPopOutOffset != maxPopOutOffset ||
        oldDelegate.config.strokeWidth != config.strokeWidth ||
        oldDelegate.config.trackColor != config.trackColor ||
        oldDelegate.dividerColor != dividerColor ||
        !_listEquals(oldDelegate.segments, segments);
  }

  static bool _listEquals(
    List<ClayDonutSegment> a,
    List<ClayDonutSegment> b,
  ) {
    if (identical(a, b)) {
      return true;
    }
    if (a.length != b.length) {
      return false;
    }
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) {
        return false;
      }
    }
    return true;
  }
}

/// Interactive 60/120 FPS 3D Claymorphism Donut Chart with polar hit-testing and 120ms spring pop-out.
class ClayDonutChart extends StatefulWidget {
  const ClayDonutChart({
    super.key,
    required this.segments,
    this.size = 240.0,
    this.strokeWidth = 30.0,
    this.maxPopOutOffset = 8.0,
    this.selectedIndex,
    this.onSegmentSelected,
    this.currency = 'IDR',
    this.isMasked = false,
    this.totalLabel = 'Total Pengeluaran',
    this.emptyLabel = 'Belum Ada Data',
    this.centerChild,
  });

  final List<ClayDonutSegment> segments;
  final double size;
  final double strokeWidth;
  final double maxPopOutOffset;
  final int? selectedIndex;
  final ValueChanged<int?>? onSegmentSelected;
  final String currency;
  final bool isMasked;
  final String totalLabel;
  final String emptyLabel;
  final Widget? centerChild;

  @override
  State<ClayDonutChart> createState() => _ClayDonutChartState();
}

class _ClayDonutChartState extends State<ClayDonutChart>
    with SingleTickerProviderStateMixin {
  static const Duration _popDuration = Duration(milliseconds: 120);

  late final AnimationController _popController;
  late final Animation<double> _popAnimation;
  int? _internalSelectedIndex;

  int? get _effectiveSelectedIndex =>
      widget.onSegmentSelected != null ? widget.selectedIndex : _internalSelectedIndex;

  @override
  void initState() {
    super.initState();
    _popController = AnimationController(
      vsync: this,
      duration: _popDuration,
    );
    _popAnimation = CurvedAnimation(
      parent: _popController,
      curve: Curves.easeOutBack,
    );
    if (_effectiveSelectedIndex != null) {
      _popController.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant ClayDonutChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    final int? nextSelected = _effectiveSelectedIndex;
    final int? prevSelected = oldWidget.onSegmentSelected != null
        ? oldWidget.selectedIndex
        : _internalSelectedIndex;

    if (nextSelected == null && prevSelected != null) {
      _animatePop(reverse: true);
    } else if (nextSelected != null && nextSelected != prevSelected) {
      _popController.value = 0.0;
      _animatePop(reverse: false);
    }
  }

  @override
  void dispose() {
    _popController.dispose();
    super.dispose();
  }

  void _animatePop({required bool reverse}) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _popController.value = reverse ? 0.0 : 1.0;
      return;
    }
    if (reverse) {
      _popController.reverse();
    } else {
      _popController.forward(from: 0.0);
    }
  }

  void _handleTapUp(
    TapUpDetails details,
    List<ChartAngleSegment> angleSegments,
  ) {
    if (angleSegments.isEmpty) {
      return;
    }

    final double centerCoord = widget.size / 2.0;
    final double dx = details.localPosition.dx - centerCoord;
    final double dy = details.localPosition.dy - centerCoord;

    final double outerInset =
        (widget.strokeWidth / 2.0) + widget.maxPopOutOffset + 8.0;
    final double radius = (widget.size / 2.0) - outerInset;
    final double innerRadius =
        math.max(0.0, radius - (widget.strokeWidth / 2.0) - 8.0);
    final double outerRadius = radius + (widget.strokeWidth / 2.0) + 12.0;

    final int? hitIndex = ChartAngleCalculator.hitTestPolar(
      dx: dx,
      dy: dy,
      innerRadius: innerRadius,
      outerRadius: outerRadius,
      segments: angleSegments,
    );

    if (hitIndex == null) {
      return;
    }

    final int? current = _effectiveSelectedIndex;
    final int? nextSelection = current == hitIndex ? null : hitIndex;

    if (widget.onSegmentSelected case final ValueChanged<int?> callback) {
      callback(nextSelection);
    } else {
      setState(() {
        _internalSelectedIndex = nextSelection;
      });
      _animatePop(reverse: nextSelection == null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color surfaceColor = theme.colorScheme.surface;
    final Color trackColor = isDark
        ? ClayColors.surfaceContainerDarkHigh
        : ClayColors.surfaceContainerHigh;
    final Color shadowColor =
        isDark ? ClayColors.shadowDarkDark : ClayColors.shadowDark;
    final Color highlightColor = Colors.white.withAlpha(isDark ? 48 : 115);

    final ClayChartVisualConfig config = ClayChartVisualConfig(
      trackColor: trackColor,
      shadowColor: shadowColor,
      highlightColor: highlightColor,
      strokeWidth: widget.strokeWidth,
    );

    final List<ChartAngleSegment> angleSegments =
        ChartAngleCalculator.computeSegments(
      widget.segments.map((ClayDonutSegment s) => s.amountMinorUnits).toList(),
    );

    final int? activeIndex = _effectiveSelectedIndex;
    final double holeDiameter =
        math.max(0.0, widget.size - (widget.strokeWidth * 2.0) - 34.0);

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: RepaintBoundary(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (TapUpDetails details) =>
              _handleTapUp(details, angleSegments),
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedBuilder(
                animation: _popAnimation,
                builder: (BuildContext context, Widget? child) {
                  final double popOffset = activeIndex != null
                      ? widget.maxPopOutOffset * _popAnimation.value
                      : 0.0;
                  return CustomPaint(
                    size: Size.square(widget.size),
                    painter: ClayDonutChartPainter(
                      config: config,
                      segments: widget.segments,
                      selectedIndex: activeIndex,
                      popOutOffset: popOffset,
                      maxPopOutOffset: widget.maxPopOutOffset,
                      dividerColor: surfaceColor.withAlpha(210),
                    ),
                  );
                },
              ),
              SizedBox(
                width: holeDiameter,
                height: holeDiameter,
                child: Center(
                  child: widget.centerChild ??
                      _DonutCenterSummary(
                        segments: widget.segments,
                        angleSegments: angleSegments,
                        selectedIndex: activeIndex,
                        currency: widget.currency,
                        isMasked: widget.isMasked,
                        totalLabel: widget.totalLabel,
                        emptyLabel: widget.emptyLabel,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DonutCenterSummary extends StatelessWidget {
  const _DonutCenterSummary({
    required this.segments,
    required this.angleSegments,
    required this.selectedIndex,
    required this.currency,
    required this.isMasked,
    required this.totalLabel,
    required this.emptyLabel,
  });

  final List<ClayDonutSegment> segments;
  final List<ChartAngleSegment> angleSegments;
  final int? selectedIndex;
  final String currency;
  final bool isMasked;
  final String totalLabel;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color onSurface = theme.colorScheme.onSurface;
    final Color variantColor = theme.colorScheme.onSurfaceVariant;

    if (angleSegments.isEmpty) {
      return Text(
        emptyLabel,
        textAlign: TextAlign.center,
        style: ClayTypography.labelLg(color: variantColor),
      );
    }

    final int? idx = selectedIndex;
    final bool hasSelection = idx != null && idx >= 0 && idx < segments.length;

    final String title;
    final int amountMinorUnits;
    final String badgeText;
    final Color badgeColor;

    if (hasSelection) {
      final ClayDonutSegment seg = segments[idx];
      final ChartAngleSegment angleSeg = angleSegments[idx];
      title = seg.label;
      amountMinorUnits = seg.amountMinorUnits;
      badgeText =
          ChartAngleCalculator.formatBasisPointsPercentage(angleSeg.basisPoints);
      badgeColor = seg.color;
    } else {
      title = totalLabel;
      amountMinorUnits = segments.fold<int>(
        0,
        (int sum, ClayDonutSegment s) => sum + s.amountMinorUnits,
      );
      badgeText = '100.0%';
      badgeColor = theme.colorScheme.primary;
    }

    final String formattedAmount = isMasked
        ? AppConstants.privacyMask
        : CurrencyFormatter.formatMinorUnit(
            amountMinorUnits,
            currency: currency,
          );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: ClayTypography.labelSm(color: variantColor),
        ),
        const SizedBox(height: 4.0),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            formattedAmount,
            textAlign: TextAlign.center,
            style: ClayTypography.headlineSm(color: onSurface),
          ),
        ),
        const SizedBox(height: 4.0),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
          decoration: BoxDecoration(
            color: badgeColor.withAlpha(32),
            borderRadius: BorderRadius.circular(12.0),
          ),
          child: Text(
            badgeText,
            style: ClayTypography.labelSm(color: badgeColor),
          ),
        ),
      ],
    );
  }
}
