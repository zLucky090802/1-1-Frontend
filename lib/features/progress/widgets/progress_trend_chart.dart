import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/client_progress_indicator.dart';

class ProgressTrendChart extends StatelessWidget {
  const ProgressTrendChart({
    super.key,
    required this.indicator,
    this.height = 220,
    this.days,
    this.lineColor = const Color(0xFFF2A385),
    this.textColor = const Color(0xFF6F625D),
  });

  final ClientProgressIndicator indicator;
  final double height;
  final int? days;
  final Color lineColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    final threshold = days == null
        ? null
        : DateTime.now().subtract(Duration(days: days!));
    final entries = indicator.entries
        .where((entry) => entry.value != null)
        .where((entry) => threshold == null || !entry.recordedAt.isBefore(threshold))
        .toList(growable: false);
    final values = entries.map((entry) => entry.value!).toList();
    if (values.isEmpty && indicator.initialValue != null) {
      values.add(indicator.initialValue!);
    }
    if (values.length == 1 && indicator.latestValue != values.first) {
      values.add(indicator.latestValue!);
    }
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _ProgressTrendPainter(
          values: values,
          dates: entries.map((entry) => entry.recordedAt).toList(),
          target: indicator.targetValue,
          unit: indicator.unit,
          lineColor: lineColor,
          textColor: textColor,
        ),
      ),
    );
  }
}

class ProgressSparkline extends StatelessWidget {
  const ProgressSparkline({
    super.key,
    required this.indicator,
    this.color = const Color(0xFFF2A385),
  });

  final ClientProgressIndicator indicator;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final values = indicator.entries
        .where((entry) => entry.value != null)
        .map((entry) => entry.value!)
        .toList();
    if (values.isEmpty && indicator.latestValue != null) {
      values.add(indicator.latestValue!);
    }
    return SizedBox(
      width: 92,
      height: 32,
      child: CustomPaint(
        painter: _SparklinePainter(values: values, color: color),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  const _SparklinePainter({required this.values, required this.color});
  final List<double> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final minimum = values.reduce(
      (first, second) => math.min(first, second).toDouble(),
    );
    final maximum = values.reduce(
      (first, second) => math.max(first, second).toDouble(),
    );
    final range = maximum - minimum == 0 ? 1 : maximum - minimum;
    final points = List<Offset>.generate(values.length, (index) {
      final x = size.width * index / (values.length - 1);
      final y = size.height - (values[index] - minimum) / range * (size.height - 5) - 2;
      return Offset(x, y);
    });
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = 2.3
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );
    canvas.drawCircle(points.last, 3, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.color != color;
}

class _ProgressTrendPainter extends CustomPainter {
  _ProgressTrendPainter({
    required this.values,
    required this.dates,
    required this.target,
    required this.unit,
    required this.lineColor,
    required this.textColor,
  });

  final List<double> values;
  final List<DateTime> dates;
  final double? target;
  final String unit;
  final Color lineColor;
  final Color textColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) {
      _drawText(canvas, 'Aún no hay datos para graficar', Offset(8, size.height / 2), 12, textColor);
      return;
    }
    const left = 40.0;
    const right = 10.0;
    const top = 24.0;
    const bottom = 30.0;
    final chart = Rect.fromLTRB(left, top, size.width - right, size.height - bottom);
    if (chart.width <= 0 || chart.height <= 0) return;

    final allValues = [...values, if (target != null) target!];
    var minValue = allValues.reduce(
      (first, second) => math.min(first, second).toDouble(),
    );
    var maxValue = allValues.reduce(
      (first, second) => math.max(first, second).toDouble(),
    );
    if (minValue == maxValue) {
      minValue -= 1;
      maxValue += 1;
    }
    final padding = (maxValue - minValue) * .12;
    minValue -= padding;
    maxValue += padding;
    final range = maxValue - minValue;

    final gridPaint = Paint()
      ..color = textColor.withValues(alpha: .12)
      ..strokeWidth = 1;
    for (var index = 0; index < 4; index++) {
      final y = chart.top + chart.height * index / 3;
      canvas.drawLine(Offset(chart.left, y), Offset(chart.right, y), gridPaint);
      final value = maxValue - range * index / 3;
      _drawText(
        canvas,
        '${_number(value)}${unit.isEmpty ? '' : ' $unit'}',
        Offset(0, y - 7),
        10,
        textColor,
      );
    }

    double yFor(double value) => chart.bottom - (value - minValue) / range * chart.height;

    if (target != null) {
      final y = yFor(target!);
      final targetPaint = Paint()
        ..color = const Color(0xFF9B7565)
        ..strokeWidth = 1.3;
      const dashWidth = 5.0;
      const gap = 4.0;
      var x = chart.left;
      while (x < chart.right) {
        canvas.drawLine(Offset(x, y), Offset(math.min(x + dashWidth, chart.right), y), targetPaint);
        x += dashWidth + gap;
      }
      final label = 'Meta ${_number(target!)}${unit.isEmpty ? '' : ' $unit'}';
      _drawText(canvas, label, Offset(chart.right - 78, y - 17), 10, const Color(0xFF8B5B43));
    }

    final points = List<Offset>.generate(values.length, (index) {
      final x = values.length == 1
          ? chart.center.dx
          : chart.left + chart.width * index / (values.length - 1);
      return Offset(x, yFor(values[index]));
    });
    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(path, linePaint);
    final pointPaint = Paint()..color = lineColor;
    final centerPaint = Paint()..color = Colors.white;
    for (var index = 0; index < points.length; index++) {
      canvas.drawCircle(points[index], 5.5, pointPaint);
      canvas.drawCircle(points[index], 2.7, centerPaint);
      final isEdge = index == 0 || index == points.length - 1;
      if (values.length <= 5 || isEdge) {
        _drawText(
          canvas,
          _number(values[index]),
          Offset(
            math.min(points[index].dx - 13, chart.right - 45).toDouble(),
            points[index].dy - 21,
          ),
          10,
          textColor,
        );
      }
      final isDateLabel =
          index == 0 || index == points.length ~/ 2 || index == points.length - 1;
      if (dates.length == values.length && isDateLabel) {
        final date = dates[index];
        _drawText(
          canvas,
          '${date.day}/${date.month}',
          Offset(
            math.min(points[index].dx - 14, chart.right - 34).toDouble(),
            chart.bottom + 8,
          ),
          9,
          textColor,
        );
      }
    }
  }

  static String _number(double value) => value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1).replaceAll('.', ',');

  static void _drawText(Canvas canvas, String text, Offset offset, double size, Color color) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: TextStyle(color: color, fontSize: size)),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: 120);
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _ProgressTrendPainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.target != target ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.textColor != textColor;
}
