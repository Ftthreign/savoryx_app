import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Visual configuration contract for Claymorphism 3D Canvas chart painters.
@immutable
class ClayChartVisualConfig {
  const ClayChartVisualConfig({
    required this.trackColor,
    required this.shadowColor,
    required this.highlightColor,
    this.strokeWidth = 28.0,
    this.shadowBlurSigma = 6.0,
    this.shadowOffset = const Offset(3.0, 5.0),
  });

  final Color trackColor;
  final Color shadowColor;
  final Color highlightColor;
  final double strokeWidth;
  final double shadowBlurSigma;
  final Offset shadowOffset;
}

/// Abstract Open/Closed base painter providing 3D Claymorphism arc raster primitives.
abstract class ClayChartPainter extends CustomPainter {
  const ClayChartPainter({required this.config});

  final ClayChartVisualConfig config;

  /// Draws a soft ambient 3D shadow underneath an arc to create elevated depth.
  void drawSoftShadowArc({
    required Canvas canvas,
    required Rect arcRect,
    required double startRadians,
    required double sweepRadians,
    required double strokeWidth,
    Color? color,
    StrokeCap strokeCap = StrokeCap.butt,
  }) {
    if (sweepRadians <= 0) {
      return;
    }

    final Paint shadowPaint = Paint()
      ..color = color ?? config.shadowColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = strokeCap
      ..maskFilter = ui.MaskFilter.blur(
        ui.BlurStyle.normal,
        config.shadowBlurSigma,
      );

    canvas.drawArc(
      arcRect.shift(config.shadowOffset),
      startRadians,
      sweepRadians,
      false,
      shadowPaint,
    );
  }

  /// Draws a puffy Claymorphism arc with a top-left specular inner highlight rim.
  void drawClayArcWithSpecular({
    required Canvas canvas,
    required Rect arcRect,
    required double startRadians,
    required double sweepRadians,
    required double strokeWidth,
    required Color fillColor,
    Color? specularColor,
    StrokeCap strokeCap = StrokeCap.butt,
  }) {
    if (sweepRadians <= 0) {
      return;
    }

    final Paint bodyPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = strokeCap;

    canvas.drawArc(arcRect, startRadians, sweepRadians, false, bodyPaint);

    // Subtle specular glint shifted toward the inner-upper rim for 3D clay volume.
    final Paint glintPaint = Paint()
      ..color = specularColor ?? config.highlightColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth * 0.22
      ..strokeCap = strokeCap;

    canvas.drawArc(
      arcRect.deflate(strokeWidth * 0.24),
      startRadians,
      sweepRadians,
      false,
      glintPaint,
    );
  }
}
