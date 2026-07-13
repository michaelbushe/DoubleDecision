import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Draws the peripheral signs.
///
/// The **target** is the classic Route 66 highway shield. **Distractors** are
/// other road-sign shapes (a yellow diamond, a red octagon, a circular sign).
/// The peripheral task is to locate the single Route 66 shield among the
/// distractors, so target and decoys must be distinguishable on close
/// inspection but similar enough at a glance and in peripheral vision to be
/// genuinely confusable.
class SignPainter {
  const SignPainter._();

  /// Paints the Route 66 shield centred at [center] within a box of [size].
  static void paintRoute66(Canvas canvas, Offset center, double size) {
    final w = size;
    final h = size * 1.1;
    final rect = Rect.fromCenter(center: center, width: w, height: h);

    final shield = _shieldPath(rect);
    canvas.drawPath(shield, Paint()..color = Colors.white);
    canvas.drawPath(
      shield,
      Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = size * 0.06,
    );

    _text(
      canvas,
      'ROUTE',
      center.translate(0, -h * 0.22),
      size * 0.16,
      Colors.black,
      FontWeight.w700,
    );
    _text(
      canvas,
      '66',
      center.translate(0, h * 0.08),
      size * 0.42,
      Colors.black,
      FontWeight.w900,
    );
  }

  /// Paints a distractor sign. [variant] selects the shape.
  static void paintDistractor(
    Canvas canvas,
    Offset center,
    double size,
    int variant,
  ) {
    switch (variant % 3) {
      case 0:
        _diamond(canvas, center, size);
        break;
      case 1:
        _octagon(canvas, center, size);
        break;
      default:
        _circle(canvas, center, size);
    }
  }

  static Path _shieldPath(Rect r) {
    // A US-route style shield: rounded shoulders tapering to a point.
    final p = Path();
    final cx = r.center.dx;
    p.moveTo(cx, r.top);
    p.lineTo(r.right - r.width * 0.12, r.top + r.height * 0.06);
    p.quadraticBezierTo(
      r.right,
      r.top + r.height * 0.10,
      r.right,
      r.top + r.height * 0.34,
    );
    p.lineTo(r.right, r.top + r.height * 0.52);
    p.quadraticBezierTo(r.right, r.bottom - r.height * 0.10, cx, r.bottom);
    p.quadraticBezierTo(
      r.left,
      r.bottom - r.height * 0.10,
      r.left,
      r.top + r.height * 0.52,
    );
    p.lineTo(r.left, r.top + r.height * 0.34);
    p.quadraticBezierTo(
      r.left,
      r.top + r.height * 0.10,
      r.left + r.width * 0.12,
      r.top + r.height * 0.06,
    );
    p.close();
    return p;
  }

  static void _diamond(Canvas canvas, Offset c, double size) {
    final s = size * 0.55;
    final p = Path()
      ..moveTo(c.dx, c.dy - s)
      ..lineTo(c.dx + s, c.dy)
      ..lineTo(c.dx, c.dy + s)
      ..lineTo(c.dx - s, c.dy)
      ..close();
    canvas.drawPath(p, Paint()..color = const Color(0xFFFDD835));
    canvas.drawPath(
      p,
      Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = size * 0.06,
    );
  }

  static void _octagon(Canvas canvas, Offset c, double size) {
    final r = size * 0.52;
    final p = Path();
    for (var i = 0; i < 8; i++) {
      final a = (i / 8) * 6.283185307 + 0.3927; // rotate so a flat edge is up
      final pt = Offset(c.dx + r * math.cos(a), c.dy + r * math.sin(a));
      if (i == 0) {
        p.moveTo(pt.dx, pt.dy);
      } else {
        p.lineTo(pt.dx, pt.dy);
      }
    }
    p.close();
    canvas.drawPath(p, Paint()..color = const Color(0xFFD32F2F));
    canvas.drawPath(
      p,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = size * 0.06,
    );
  }

  static void _circle(Canvas canvas, Offset c, double size) {
    canvas.drawCircle(c, size * 0.5, Paint()..color = const Color(0xFF1565C0));
    canvas.drawCircle(
      c,
      size * 0.5,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = size * 0.06,
    );
  }

  static void _text(
    Canvas canvas,
    String s,
    Offset center,
    double fontSize,
    Color color,
    FontWeight weight,
  ) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: weight,
          height: 1.0,
          letterSpacing: -0.5,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }
}
