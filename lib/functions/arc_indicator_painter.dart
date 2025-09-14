// ignore_for_file: deprecated_member_use

import 'dart:math';
import 'package:flutter/material.dart';

class ArcIndicatorPainter extends CustomPainter {
  final double minPace;
  final double maxPace;
  final double currentPace;
  final bool isDarkMode;
  final bool isMiles;

  ArcIndicatorPainter({
    required this.minPace,
    required this.maxPace,
    required this.currentPace,
    required this.isDarkMode,
    this.isMiles = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width / 2.2;
    final innerRadius = size.width / 2.6;
    final baseColor = isDarkMode ? Colors.grey[800]! : Colors.grey[300]!;

    // Outer Background Arc
    final basePaint = Paint()
      ..color = baseColor
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: outerRadius),
      pi * 0.75,
      pi * 1.5,
      false,
      basePaint,
    );

    // Target Pace Highlight
    final highlightPaint = Paint()
      ..color = const Color.fromARGB(255, 255, 136, 0)
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    int maxSpeed = isMiles ? 12 : 20;
    double startAngle =
        pi * 0.75 + (minPace / maxSpeed.toDouble()) * (pi * 1.5);
    double sweepAngle =
        ((maxPace - minPace) / maxSpeed.toDouble()) * (pi * 1.5);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: outerRadius),
      startAngle,
      sweepAngle,
      false,
      highlightPaint,
    );

    // Inner Arc with Tick Marks
    final tickPaint = Paint()
      ..color = isDarkMode ? Colors.grey[500]! : Colors.grey[600]!
      ..strokeWidth = 1.5;

    int tickInterval = isMiles ? 1 : 2;
    for (int i = 0; i <= maxSpeed; i++) {
      double angle = pi * 0.75 + (i / maxSpeed) * (pi * 1.5);
      Offset innerPoint = Offset(
        center.dx + innerRadius * cos(angle),
        center.dy + innerRadius * sin(angle),
      );
      Offset outerPoint = Offset(
        center.dx + (innerRadius + 8) * cos(angle),
        center.dy + (innerRadius + 8) * sin(angle),
      );

      canvas.drawLine(innerPoint, outerPoint, tickPaint);

      if (i % tickInterval == 0) {
        final textPainter = TextPainter(
          text: TextSpan(
            text: "$i",
            style: TextStyle(
              color: isDarkMode ? Colors.white70 : Colors.black87,
              fontSize: 10,
            ),
          ),
          textDirection: TextDirection.ltr,
        );
        textPainter.layout();
        Offset labelOffset = Offset(
          center.dx + (innerRadius - 15) * cos(angle) - textPainter.width / 2,
          center.dy + (innerRadius - 15) * sin(angle) - textPainter.height / 2,
        );
        textPainter.paint(canvas, labelOffset);
      }
    }

    // Draw Triangle Pointer for Current Pace
    num clampedPace = currentPace.clamp(0, maxSpeed.toDouble());
    double arrowAngle = pi * 0.75 + (clampedPace / maxSpeed) * (pi * 1.5);

    Path triangle = Path();
    triangle.moveTo(
      center.dx + (outerRadius + 5) * cos(arrowAngle),
      center.dy + (outerRadius + 5) * sin(arrowAngle),
    );
    triangle.lineTo(
      center.dx + (outerRadius - 12) * cos(arrowAngle - 0.04),
      center.dy + (outerRadius - 12) * sin(arrowAngle - 0.04),
    );
    triangle.lineTo(
      center.dx + (outerRadius - 12) * cos(arrowAngle + 0.04),
      center.dy + (outerRadius - 12) * sin(arrowAngle + 0.04),
    );
    triangle.close();

    final arrowPaint = Paint()
      ..color = const Color.fromARGB(255, 203, 0, 0)
      ..style = PaintingStyle.fill;

    canvas.drawPath(triangle, arrowPaint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}
