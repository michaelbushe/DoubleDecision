import 'package:flutter/material.dart';

import '../models/session.dart';

/// A lightweight, dependency-free line chart of exposure threshold (ms) over
/// successive sessions. Lower is better, so downward = improvement.
class ThresholdChart extends StatelessWidget {
  const ThresholdChart({super.key, required this.sessions});

  final List<TrainingSession> sessions;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (sessions.length < 2) {
      return Center(
        child: Text(
          'Complete a few sessions to see your progress here.',
          textAlign: TextAlign.center,
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
      );
    }
    return CustomPaint(
      painter: _ChartPainter(
        sessions: sessions,
        line: scheme.primary,
        fill: scheme.primary.withValues(alpha: 0.12),
        grid: scheme.outlineVariant,
        text: scheme.onSurfaceVariant,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _ChartPainter extends CustomPainter {
  _ChartPainter({
    required this.sessions,
    required this.line,
    required this.fill,
    required this.grid,
    required this.text,
  });

  final List<TrainingSession> sessions;
  final Color line;
  final Color fill;
  final Color grid;
  final Color text;

  @override
  void paint(Canvas canvas, Size size) {
    const padLeft = 44.0;
    const padBottom = 24.0;
    const padTop = 12.0;
    const padRight = 12.0;
    final plot = Rect.fromLTRB(
      padLeft,
      padTop,
      size.width - padRight,
      size.height - padBottom,
    );

    final values = sessions.map((s) => s.thresholdMs).toList();
    var maxV = values.reduce((a, b) => a > b ? a : b);
    var minV = values.reduce((a, b) => a < b ? a : b);
    if (maxV == minV) {
      maxV += 10;
      minV = (minV - 10).clamp(0, double.infinity);
    }
    // Pad the range a little.
    final range = maxV - minV;
    maxV += range * 0.1;
    minV = (minV - range * 0.1).clamp(0, double.infinity);

    // Gridlines + y labels (3 lines).
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var i = 0; i <= 2; i++) {
      final t = i / 2;
      final y = plot.bottom - t * plot.height;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), gridPaint);
      final v = minV + t * (maxV - minV);
      _label(canvas, '${v.round()}', Offset(4, y - 6), text, 11);
    }

    Offset pointFor(int i) {
      final x = sessions.length == 1
          ? plot.center.dx
          : plot.left + (i / (sessions.length - 1)) * plot.width;
      final norm = (values[i] - minV) / (maxV - minV);
      final y = plot.bottom - norm * plot.height;
      return Offset(x, y);
    }

    final path = Path();
    final area = Path();
    for (var i = 0; i < sessions.length; i++) {
      final p = pointFor(i);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
        area.moveTo(p.dx, plot.bottom);
        area.lineTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
        area.lineTo(p.dx, p.dy);
      }
    }
    area.lineTo(pointFor(sessions.length - 1).dx, plot.bottom);
    area.close();

    canvas.drawPath(area, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round,
    );
    for (var i = 0; i < sessions.length; i++) {
      canvas.drawCircle(pointFor(i), 3, Paint()..color = line);
    }

    _label(canvas, 'ms', Offset(4, padTop - 4), text, 10);
  }

  void _label(Canvas canvas, String s, Offset at, Color color, double size) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(color: color, fontSize: size),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, at);
  }

  @override
  bool shouldRepaint(covariant _ChartPainter old) =>
      old.sessions.length != sessions.length;
}
