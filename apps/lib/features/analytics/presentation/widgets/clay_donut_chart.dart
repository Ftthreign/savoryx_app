import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:savoryx/core/theme/clay_chart_painter.dart';
import 'package:savoryx/core/theme/clay_colors.dart';
import 'package:savoryx/core/utils/chart_angle_calculator.dart';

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
    this.dividerColor,
  }) : angleSegments = ChartAngleCalculator.computeSegments(
          segments.map((ClayDonutSegment s) => s.amountMinorUnits).toList(),
        );

  final List<ClayDonutSegment> segments;
  final List<ChartAngleSegment> angleSegments;
  final int? selectedIndex;
  final double popOutOffset;
  final Color? dividerColor;

  @override
  void paint(Canvas canvas, Size size) {
    final double minDim = math.min(size.width, size.height);
    if (minDim <= config.strokeWidth + 16.0) {
      return;
    }

    final Offset center = Offset(size.width / 2.0, size.height / 2.0);
    // Reserve radial margin so shadows and pop-out segments never clip inside Canvas bounds.
    final double outerInset = (config.strokeWidth / 2.0) + popOutOffset + 8.0;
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

/// 60/120 FPS isolated 3D Claymorphism Donut Chart widget wrapping [ClayDonutChartPainter].
class ClayDonutChart extends StatelessWidget {
  const ClayDonutChart({
    super.key,
    required this.segments,
    this.size = 240.0,
    this.strokeWidth = 30.0,
    this.selectedIndex,
    this.popOutOffset = 0.0,
    this.centerChild,
  });

  final List<ClayDonutSegment> segments;
  final double size;
  final double strokeWidth;
  final int? selectedIndex;
  final double popOutOffset;
  final Widget? centerChild;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color surfaceColor = theme.colorScheme.surface;
    final Color trackColor =
        isDark ? ClayColors.surfaceContainerDarkHigh : ClayColors.surfaceContainerHigh;
    final Color shadowColor =
        isDark ? ClayColors.shadowDarkDark : ClayColors.shadowDark;
    final Color highlightColor = Colors.white.withAlpha(isDark ? 48 : 115);

    final ClayChartVisualConfig config = ClayChartVisualConfig(
      trackColor: trackColor,
      shadowColor: shadowColor,
      highlightColor: highlightColor,
      strokeWidth: strokeWidth,
    );

    final double holeDiameter = math.max(0.0, size - (strokeWidth * 2.0) - 32.0);

    return SizedBox(
      width: size,
      height: size,
      child: RepaintBoundary(
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: Size.square(size),
              painter: ClayDonutChartPainter(
                config: config,
                segments: segments,
                selectedIndex: selectedIndex,
                popOutOffset: popOutOffset,
                dividerColor: surfaceColor.withAlpha(210),
              ),
            ),
            if (centerChild != null)
              SizedBox(
                width: holeDiameter,
                height: holeDiameter,
                child: Center(child: centerChild),
              ),
          ],
        ),
      ),
    );
  }
}
