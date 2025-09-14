import 'package:flutter/material.dart';

class GpsSignalPainter extends CustomPainter {
  final double? accuracy;
  final bool isDarkMode;

  GpsSignalPainter({required this.accuracy, required this.isDarkMode});

  @override
  void paint(Canvas canvas, Size size) {
    final inactiveBarColor = isDarkMode ? Colors.grey[700]! : Colors.grey[400]!;
    final paint = Paint()..style = PaintingStyle.fill;

    int bars;
    Color barColor;
    if (accuracy == null || accuracy! > 60) {
      bars = 0;
      barColor = isDarkMode ? Colors.red[200]! : Colors.red[700]!;
    } else if (accuracy! <= 10) {
      bars = 5;
      barColor = isDarkMode ? Colors.green[300]! : Colors.green;
    } else if (accuracy! <= 20) {
      bars = 4;
      barColor = isDarkMode ? Colors.green[200]! : Colors.green[700]!;
    } else if (accuracy! <= 30) {
      bars = 3;
      barColor = isDarkMode ? Colors.yellow[300]! : Colors.yellow[700]!;
    } else if (accuracy! <= 40) {
      bars = 2;
      barColor = isDarkMode ? Colors.orange[300]! : Colors.orange;
    } else {
      bars = 1;
      barColor = isDarkMode ? Colors.red[200]! : Colors.red[700]!;
    }

    const minBarWidth = 10.0;
    const maxBarWidth = 100.0;
    const barSpacing = 4.0;
    const cornerRadius = 3.0;
    final barHeight = (size.height - (4 * barSpacing)) / 7;

    // Right edge position (all bars will end here)
    final rightEdge = size.width;

    for (int i = 0; i < 5; i++) {
      final barWidth = minBarWidth + (i * ((maxBarWidth - minBarWidth) / 4));

      // Align right edges → x = rightEdge - barWidth
      final dx = rightEdge - barWidth;
      final dy = size.height - (i + 1) * (barHeight + barSpacing);

      final barPath = Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(dx, dy, barWidth, barHeight),
            const Radius.circular(cornerRadius),
          ),
        );

      paint.color = (4 - i) < bars ? barColor : inactiveBarColor;
      canvas.drawPath(barPath, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
