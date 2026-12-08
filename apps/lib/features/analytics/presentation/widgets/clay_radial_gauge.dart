import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:savoryx/core/theme/clay_chart_painter.dart';
import 'package:savoryx/core/theme/clay_colors.dart';
import 'package:savoryx/core/theme/clay_typography.dart';
import 'package:savoryx/core/utils/chart_angle_calculator.dart';
import 'package:savoryx/core/utils/financial_math.dart';

/// Velocity status classification matching official Claymorphism gauge zones.
enum VelocityPaceZone {
  onTrack,
  caution,
  overspending,
}

/// Resolves [VelocityPaceZone] cleanly from integer basis points (0..10000).
VelocityPaceZone resolveVelocityZone(int basisPoints) {
  final int clamped = basisPoints.clamp(0, FinancialMath.basisPointsScale);
  if (clamped <= 5000) {
    return VelocityPaceZone.onTrack;
  }
  if (clamped <= 8500) {
    return VelocityPaceZone.caution;
  }
  return VelocityPaceZone.overspending;
}

/// Tactile 3D Claymorphism Radial Velocity Gauge CustomPainter extending [ClayChartPainter].
class ClayRadialGaugePainter extends ClayChartPainter {
  const ClayRadialGaugePainter({
    required super.config,
    required this.needleMillidegrees,
    required this.safeZoneColor,
    required this.cautionZoneColor,
    required this.dangerZoneColor,
    required this.needleColor,
    required this.hubHighlightColor,
    this.sweepGapMillidegrees = 450,
  });

  /// Animated or resting needle angle in millidegrees (`15000..39000`).
  final double needleMillidegrees;
  final Color safeZoneColor;
  final Color cautionZoneColor;
  final Color dangerZoneColor;
  final Color needleColor;
  final Color hubHighlightColor;
  final int sweepGapMillidegrees;

  @override
  void paint(Canvas canvas, Size size) {
    final double minDim = math.min(size.width, size.height);
    if (minDim <= config.strokeWidth + 24.0) {
      return;
    }

    final Offset center = Offset(size.width / 2.0, size.height * 0.54);
    final double radius = math.min(size.width, size.height) * 0.40;
    if (radius <= config.strokeWidth / 2.0) {
      return;
    }

    final Rect arcRect = Rect.fromCircle(center: center, radius: radius);

    // Zone breakdown:
    //   0%..50%   -> 12,000 millidegrees (Sage Green #8DB355)
    //   50%..85%  ->  8,400 millidegrees (Butter Yellow #FFEA93)
    //   85%..100% ->  3,600 millidegrees (Crimson Red #D90000)
    final List<({int start, int sweep, Color color})> zones = <({
      int start,
      int sweep,
      Color color,
    })>[
      (
        start: ChartAngleCalculator.gaugeStartMillidegrees,
        sweep: 12000 - sweepGapMillidegrees,
        color: safeZoneColor,
      ),
      (
        start: ChartAngleCalculator.gaugeStartMillidegrees + 12000,
        sweep: 8400 - sweepGapMillidegrees,
        color: cautionZoneColor,
      ),
      (
        start: ChartAngleCalculator.gaugeStartMillidegrees + 20400,
        sweep: 3600,
        color: dangerZoneColor,
      ),
    ];

    // Pass 1: Soft ambient clay track shadow
    drawSoftShadowArc(
      canvas: canvas,
      arcRect: arcRect,
      startRadians:
          ChartAngleSegment.toRadians(ChartAngleCalculator.gaugeStartMillidegrees),
      sweepRadians:
          ChartAngleSegment.toRadians(ChartAngleCalculator.gaugeSweepMillidegrees),
      strokeWidth: config.strokeWidth,
      strokeCap: StrokeCap.round,
    );

    // Pass 2: Zoned 3D clay segments with specular top-left highlights
    for (final zone in zones) {
      if (zone.sweep <= 0) {
        continue;
      }
      drawClayArcWithSpecular(
        canvas: canvas,
        arcRect: arcRect,
        startRadians: ChartAngleSegment.toRadians(zone.start),
        sweepRadians: ChartAngleSegment.toRadians(zone.sweep),
        strokeWidth: config.strokeWidth,
        fillColor: zone.color,
        strokeCap: StrokeCap.round,
      );
    }

    // Pass 3: Tactile floating needle + soft blurred drop shadow
    _paintFloatingNeedle(canvas, center, radius);
  }

  void _paintFloatingNeedle(Canvas canvas, Offset center, double radius) {
    final double clampedMilli = needleMillidegrees.clamp(
      ChartAngleCalculator.gaugeStartMillidegrees.toDouble(),
      (ChartAngleCalculator.gaugeStartMillidegrees +
              ChartAngleCalculator.gaugeSweepMillidegrees)
          .toDouble(),
    );
    final double rad = clampedMilli * math.pi / 18000.0;
    final double needleLength = radius - (config.strokeWidth * 0.62);
    final Offset tip = Offset(
      center.dx + needleLength * math.cos(rad),
      center.dy + needleLength * math.sin(rad),
    );
    final Offset tail = Offset(
      center.dx - (10.0 * math.cos(rad)),
      center.dy - (10.0 * math.sin(rad)),
    );

    // Tapered triangular needle path with rounded hub
    final double perpRad = rad + (math.pi / 2.0);
    const double baseHalfWidth = 5.0;
    final Offset baseLeft = Offset(
      center.dx + baseHalfWidth * math.cos(perpRad),
      center.dy + baseHalfWidth * math.sin(perpRad),
    );
    final Offset baseRight = Offset(
      center.dx - baseHalfWidth * math.cos(perpRad),
      center.dy - baseHalfWidth * math.sin(perpRad),
    );

    final Path needlePath = Path()
      ..moveTo(tail.dx, tail.dy)
      ..lineTo(baseLeft.dx, baseLeft.dy)
      ..lineTo(tip.dx, tip.dy)
      ..lineTo(baseRight.dx, baseRight.dy)
      ..close();

    // Floating specular drop shadow shifted down-right
    final Paint shadowPaint = Paint()
      ..color = config.shadowColor.withAlpha(155)
      ..style = PaintingStyle.fill
      ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 5.0);

    canvas.drawPath(needlePath.shift(const Offset(2.0, 4.0)), shadowPaint);
    canvas.drawCircle(center + const Offset(2.0, 4.0), 12.0, shadowPaint);

    // Main needle body
    final Paint needlePaint = Paint()
      ..color = needleColor
      ..style = PaintingStyle.fill;
    canvas.drawPath(needlePath, needlePaint);

    // Center tactile clay cap + specular reflection glint
    canvas.drawCircle(center, 11.0, needlePaint);
    final Paint capHighlight = Paint()
      ..color = hubHighlightColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center + const Offset(-2.5, -2.5), 4.2, capHighlight);
  }

  @override
  bool shouldRepaint(covariant ClayRadialGaugePainter oldDelegate) {
    return oldDelegate.needleMillidegrees != needleMillidegrees ||
        oldDelegate.safeZoneColor != safeZoneColor ||
        oldDelegate.cautionZoneColor != cautionZoneColor ||
        oldDelegate.dangerZoneColor != dangerZoneColor ||
        oldDelegate.needleColor != needleColor ||
        oldDelegate.config.strokeWidth != config.strokeWidth ||
        oldDelegate.config.shadowColor != config.shadowColor;
  }
}

/// Interactive/animated 3D Claymorphism Radial Velocity Gauge displaying Burn/Savings velocity.
class ClayRadialGauge extends StatelessWidget {
  const ClayRadialGauge({
    super.key,
    required this.velocityBasisPoints,
    this.title = 'Kecepatan Belanja',
    this.subtitle,
    this.size = 210.0,
    this.strokeWidth = 20.0,
  });

  /// Deterministic constructor computing velocity basis points purely from integer minor units.
  factory ClayRadialGauge.fromAmounts({
    Key? key,
    required int spentMinorUnits,
    required int limitMinorUnits,
    String title = 'Kecepatan Belanja',
    String? subtitle,
    double size = 210.0,
    double strokeWidth = 20.0,
  }) {
    return ClayRadialGauge(
      key: key,
      velocityBasisPoints: ChartAngleCalculator.velocityBasisPointsFromAmounts(
        spentMinorUnits: spentMinorUnits,
        limitMinorUnits: limitMinorUnits,
      ),
      title: title,
      subtitle: subtitle,
      size: size,
      strokeWidth: strokeWidth,
    );
  }

  /// Current financial velocity in basis points (0..10000).
  final int velocityBasisPoints;
  final String title;
  final String? subtitle;
  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);

    final int clampedBps =
        velocityBasisPoints.clamp(0, FinancialMath.basisPointsScale);
    final double targetAngle =
        ChartAngleCalculator.gaugeNeedleMillidegrees(clampedBps).toDouble();
    final VelocityPaceZone zone = resolveVelocityZone(clampedBps);

    final Color zoneColor = switch (zone) {
      VelocityPaceZone.onTrack => ClayColors.tertiaryAccent,
      VelocityPaceZone.caution => ClayColors.secondaryDeep,
      VelocityPaceZone.overspending => ClayColors.primary,
    };

    final String statusLabel = switch (zone) {
      VelocityPaceZone.onTrack => 'Hemat / Aman',
      VelocityPaceZone.caution => 'Mendekati Batas',
      VelocityPaceZone.overspending => 'Overspending',
    };

    final ClayChartVisualConfig config = ClayChartVisualConfig(
      trackColor: isDark
          ? ClayColors.surfaceContainerDarkHigh
          : ClayColors.surfaceContainerHigh,
      shadowColor: isDark ? ClayColors.shadowDarkDark : ClayColors.shadowDark,
      highlightColor: Colors.white.withAlpha(isDark ? 55 : 130),
      strokeWidth: strokeWidth,
    );

    final double canvasHeight = size * 0.80;
    final String pctLabel =
        ChartAngleCalculator.formatBasisPointsPercentage(clampedBps);

    return RepaintBoundary(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: ClayTypography.labelMd(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6.0),
          SizedBox(
            width: size,
            height: canvasHeight,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: targetAngle),
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              builder: (BuildContext context, double animatedAngle, Widget? _) {
                return CustomPaint(
                  size: Size(size, canvasHeight),
                  painter: ClayRadialGaugePainter(
                    config: config,
                    needleMillidegrees: animatedAngle,
                    safeZoneColor: ClayColors.tertiaryAccent,
                    cautionZoneColor: ClayColors.secondaryFixed,
                    dangerZoneColor: ClayColors.primary,
                    needleColor: theme.colorScheme.onSurface,
                    hubHighlightColor: Colors.white.withAlpha(185),
                  ),
                );
              },
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              pctLabel,
              style: ClayTypography.headlineMd(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          const SizedBox(height: 4.0),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
            decoration: BoxDecoration(
              color: zoneColor.withAlpha(30),
              borderRadius: BorderRadius.circular(14.0),
            ),
            child: Text(
              statusLabel,
              style: ClayTypography.labelMd(color: zoneColor),
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 6.0),
            Text(
              subtitle ?? '',
              textAlign: TextAlign.center,
              style: ClayTypography.bodySm(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
