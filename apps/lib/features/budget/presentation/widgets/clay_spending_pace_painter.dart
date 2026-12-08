import 'package:flutter/material.dart';
import 'package:savoryx/core/utils/financial_math.dart';

/// Custom Claymorphism horizontal velocity gauge illustrating current spending
/// pace against the 100% prorated benchmark (`10000` basis points).
class ClaySpendingPacePainter extends CustomPainter {
  const ClaySpendingPacePainter({
    required this.paceBasisPoints,
    required this.trackColor,
    required this.fillColor,
    required this.highlightColor,
    required this.markerColor,
    this.barHeight = 14.0,
  });

  /// Prorated pace in basis points (`10000` == 100%, `15000` == visual max 150%).
  final int paceBasisPoints;
  final Color trackColor;
  final Color fillColor;
  final Color highlightColor;
  final Color markerColor;
  final double barHeight;

  static const int maxDisplayBasisPoints = 15000;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) {
      return;
    }

    final double effectiveHeight =
        barHeight > size.height ? size.height : barHeight;
    final double top = (size.height - effectiveHeight) / 2;
    final Radius pillRadius = Radius.circular(effectiveHeight / 2);

    final RRect trackRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, top, size.width, effectiveHeight),
      pillRadius,
    );

    final Paint trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.fill;
    canvas.drawRRect(trackRRect, trackPaint);

    final int clampedBps = paceBasisPoints.clamp(0, maxDisplayBasisPoints);
    if (clampedBps > 0) {
      final double fillWidth =
          (size.width * (clampedBps / maxDisplayBasisPoints))
              .clamp(effectiveHeight, size.width);

      final RRect fillRRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(0, top, fillWidth, effectiveHeight),
        pillRadius,
      );

      final Paint fillPaint = Paint()
        ..color = fillColor
        ..style = PaintingStyle.fill;
      canvas.drawRRect(fillRRect, fillPaint);

      // Clay specular highlight strip along the top edge of the fill capsule.
      final double glintHeight = effectiveHeight * 0.28;
      final double glintWidth =
          (fillWidth - effectiveHeight * 0.5).clamp(0.0, size.width);
      if (glintWidth > 4.0) {
        final RRect glintRRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            effectiveHeight * 0.25,
            top + effectiveHeight * 0.16,
            glintWidth,
            glintHeight,
          ),
          Radius.circular(glintHeight / 2),
        );
        final Paint glintPaint = Paint()
          ..color = highlightColor
          ..style = PaintingStyle.fill;
        canvas.drawRRect(glintRRect, glintPaint);
      }
    }

    // Draw 100% prorated benchmark tick at 10000 / 15000 (2/3 of track width).
    final double benchmarkX =
        size.width * (FinancialMath.basisPointsScale / maxDisplayBasisPoints);
    final Paint markerPaint = Paint()
      ..color = markerColor
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(benchmarkX, top - 2.0),
      Offset(benchmarkX, top + effectiveHeight + 2.0),
      markerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant ClaySpendingPacePainter oldDelegate) {
    return oldDelegate.paceBasisPoints != paceBasisPoints ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.highlightColor != highlightColor ||
        oldDelegate.markerColor != markerColor ||
        oldDelegate.barHeight != barHeight;
  }
}
