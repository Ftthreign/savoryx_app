import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:savoryx/core/utils/financial_math.dart';

/// Renders a tactile curved 3D progress arc for Sinking Fund vaults.
class ClayVaultGaugePainter extends CustomPainter {
  const ClayVaultGaugePainter({
    required this.progressBasisPoints,
    required this.trackColor,
    required this.fillColor,
    required this.highlightColor,
    this.strokeWidth = 9.0,
  });

  /// Goal progress in basis points (0..10000).
  final int progressBasisPoints;
  final Color trackColor;
  final Color fillColor;
  final Color highlightColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final double minDim = math.min(size.width, size.height);
    if (minDim <= strokeWidth) {
      return;
    }

    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = (minDim - strokeWidth) / 2;
    final Rect arcRect = Rect.fromCircle(center: center, radius: radius);

    // 270-degree open bottom horseshoe arc starting at 135 degrees.
    const double startAngle = 0.75 * math.pi;
    const double sweepTotal = 1.5 * math.pi;

    final Paint trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(arcRect, startAngle, sweepTotal, false, trackPaint);

    final int clampedBps =
        progressBasisPoints.clamp(0, FinancialMath.basisPointsScale);
    if (clampedBps == 0) {
      return;
    }

    final double progressSweep =
        sweepTotal * (clampedBps / FinancialMath.basisPointsScale);

    final Paint fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(arcRect, startAngle, progressSweep, false, fillPaint);

    // Specular clay highlight stroke on the inner arc rim.
    final Paint glintPaint = Paint()
      ..color = highlightColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth * 0.28
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      arcRect.deflate(strokeWidth * 0.14),
      startAngle,
      progressSweep,
      false,
      glintPaint,
    );
  }

  @override
  bool shouldRepaint(covariant ClayVaultGaugePainter oldDelegate) {
    return oldDelegate.progressBasisPoints != progressBasisPoints ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.highlightColor != highlightColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
