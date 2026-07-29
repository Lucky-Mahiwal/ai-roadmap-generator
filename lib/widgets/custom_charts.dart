import 'package:flutter/material.dart';

class ProgressLineChart extends StatelessWidget {
  final List<double> dataPoints; // Values from 0.0 to 1.0
  final List<String> labels;

  const ProgressLineChart({
    super.key,
    required this.dataPoints,
    required this.labels,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: CustomPaint(
        size: Size.infinite,
        painter: _LineChartPainter(
          dataPoints: dataPoints,
          labels: labels,
          lineColor: const Color(0xFF6366F1),
          fillColor: const Color(0xFF6366F1).withOpacity(0.15),
          textColor: Colors.grey.shade600,
        ),
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  final List<double> dataPoints;
  final List<String> labels;
  final Color lineColor;
  final Color fillColor;
  final Color textColor;

  _LineChartPainter({
    required this.dataPoints,
    required this.labels,
    required this.lineColor,
    required this.fillColor,
    required this.textColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double paddingBottom = 20.0;
    final double paddingLeft = 35.0;
    final double paddingTop = 10.0;
    final double paddingRight = 10.0;

    final double chartWidth = size.width - paddingLeft - paddingRight;
    final double chartHeight = size.height - paddingTop - paddingBottom;

    final Paint gridPaint = Paint()
      ..color = Colors.grey.shade200
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final Paint linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final Paint fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;

    final Paint dotOutlinePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final Paint dotInnerPaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.fill;

    // Draw horizontal grid lines and Y-axis labels
    final int yGridCount = 4;
    for (int i = 0; i <= yGridCount; i++) {
      final double fraction = i / yGridCount;
      final double y = paddingTop + chartHeight * (1 - fraction);
      canvas.drawLine(Offset(paddingLeft, y), Offset(size.width - paddingRight, y), gridPaint);

      // Draw Y label
      final int percent = (fraction * 100).toInt();
      _drawText(canvas, '$percent%', Offset(5, y - 6), textColor, 10);
    }

    if (dataPoints.isEmpty) return;

    // Calculate points coordinates
    final double xStep = chartWidth / (dataPoints.length - 1);
    final List<Offset> points = [];

    for (int i = 0; i < dataPoints.length; i++) {
      final double x = paddingLeft + (i * xStep);
      final double y = paddingTop + chartHeight * (1 - dataPoints[i].clamp(0.0, 1.0));
      points.add(Offset(x, y));
    }

    // Draw area fill under the line
    final Path fillPath = Path();
    fillPath.moveTo(points.first.dx, paddingTop + chartHeight);
    for (var point in points) {
      fillPath.lineTo(point.dx, point.dy);
    }
    fillPath.lineTo(points.last.dx, paddingTop + chartHeight);
    fillPath.close();
    canvas.drawPath(fillPath, fillPaint);

    // Draw smooth/straight connecting lines
    final Path linePath = Path();
    linePath.moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      linePath.lineTo(points[i].dx, points[i].dy);
    }
    canvas.drawPath(linePath, linePaint);

    // Draw data points as dots
    for (var point in points) {
      canvas.drawCircle(point, 6.0, dotOutlinePaint);
      canvas.drawCircle(point, 4.0, dotInnerPaint);
    }

    // Draw X-axis labels
    for (int i = 0; i < labels.length; i++) {
      if (i >= points.length) break;
      final double x = points[i].dx;
      _drawCenteredText(canvas, labels[i], Offset(x, size.height - 12), textColor, 10);
    }
  }

  void _drawText(Canvas canvas, String text, Offset offset, Color color, double fontSize) {
    final textSpan = TextSpan(
      text: text,
      style: TextStyle(color: color, fontSize: fontSize, fontWeight: FontWeight.w500),
    );
    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, offset);
  }

  void _drawCenteredText(Canvas canvas, String text, Offset offset, Color color, double fontSize) {
    final textSpan = TextSpan(
      text: text,
      style: TextStyle(color: color, fontSize: fontSize, fontWeight: FontWeight.w500),
    );
    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(offset.dx - textPainter.width / 2, offset.dy));
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) => true;
}

class TimeBarChart extends StatelessWidget {
  final List<double> hoursPoints; // Hours spent
  final List<String> labels;

  const TimeBarChart({
    super.key,
    required this.hoursPoints,
    required this.labels,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: CustomPaint(
        size: Size.infinite,
        painter: _BarChartPainter(
          hoursPoints: hoursPoints,
          labels: labels,
          barGradientColors: [
            const Color(0xFF818CF8), // Indigo light
            const Color(0xFF4F46E5), // Indigo dark
          ],
          textColor: Colors.grey.shade600,
        ),
      ),
    );
  }
}

class _BarChartPainter extends CustomPainter {
  final List<double> hoursPoints;
  final List<String> labels;
  final List<Color> barGradientColors;
  final Color textColor;

  _BarChartPainter({
    required this.hoursPoints,
    required this.labels,
    required this.barGradientColors,
    required this.textColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double paddingBottom = 20.0;
    final double paddingLeft = 35.0;
    final double paddingTop = 10.0;
    final double paddingRight = 10.0;

    final double chartWidth = size.width - paddingLeft - paddingRight;
    final double chartHeight = size.height - paddingTop - paddingBottom;

    final Paint gridPaint = Paint()
      ..color = Colors.grey.shade200
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    // Find max value for scaling
    double maxVal = 8.0;
    for (var val in hoursPoints) {
      if (val > maxVal) maxVal = val;
    }
    // Round to nearest even number
    maxVal = ((maxVal / 2).ceil() * 2).toDouble();
    if (maxVal == 0) maxVal = 8.0;

    // Draw horizontal grid lines and Y-axis labels
    final int yGridCount = 4;
    for (int i = 0; i <= yGridCount; i++) {
      final double fraction = i / yGridCount;
      final double y = paddingTop + chartHeight * (1 - fraction);
      canvas.drawLine(Offset(paddingLeft, y), Offset(size.width - paddingRight, y), gridPaint);

      // Draw Y label
      final double val = fraction * maxVal;
      _drawText(canvas, '${val.toInt()}h', Offset(5, y - 6), textColor, 10);
    }

    if (hoursPoints.isEmpty) return;

    // Calculate bars positioning
    final double barSpacing = chartWidth / hoursPoints.length;
    final double barWidth = barSpacing * 0.4; // 40% width, 60% spacing

    for (int i = 0; i < hoursPoints.length; i++) {
      final double val = hoursPoints[i];
      final double barHeight = chartHeight * (val / maxVal);
      
      final double left = paddingLeft + (i * barSpacing) + (barSpacing - barWidth) / 2;
      final double top = paddingTop + chartHeight - barHeight;
      final double right = left + barWidth;
      final double bottom = paddingTop + chartHeight;

      if (barHeight > 0) {
        final RRect rrect = RRect.fromRectAndCorners(
          Rect.fromLTRB(left, top, right, bottom),
          topLeft: const Radius.circular(6.0),
          topRight: const Radius.circular(6.0),
        );

        final Paint barPaint = Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: barGradientColors,
          ).createShader(Rect.fromLTRB(left, top, right, bottom));

        canvas.drawRRect(rrect, barPaint);
      }

      // Draw X labels centered under each bar
      _drawCenteredText(canvas, labels[i], Offset(left + barWidth / 2, size.height - 12), textColor, 10);
    }
  }

  void _drawText(Canvas canvas, String text, Offset offset, Color color, double fontSize) {
    final textSpan = TextSpan(
      text: text,
      style: TextStyle(color: color, fontSize: fontSize, fontWeight: FontWeight.w500),
    );
    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, offset);
  }

  void _drawCenteredText(Canvas canvas, String text, Offset offset, Color color, double fontSize) {
    final textSpan = TextSpan(
      text: text,
      style: TextStyle(color: color, fontSize: fontSize, fontWeight: FontWeight.w500),
    );
    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(offset.dx - textPainter.width / 2, offset.dy));
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) => true;
}
