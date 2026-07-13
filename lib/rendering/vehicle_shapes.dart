import 'package:flutter/material.dart';

import '../models/vehicle.dart';

/// Draws stylised side-on vehicle silhouettes.
///
/// Each silhouette is drawn to fill [rect]. The shapes are deliberately simple
/// and share a common wheel/body construction so that neighbouring
/// [VehicleShape]s look genuinely similar — that similarity is what makes the
/// central decision hard at higher levels.
class VehicleShapes {
  const VehicleShapes._();

  static void paint(Canvas canvas, Rect rect, Vehicle vehicle) {
    final w = rect.width;
    final h = rect.height;
    final left = rect.left;
    final top = rect.top;

    // Body baseline / wheel geometry shared by every shape.
    final wheelRadius = h * 0.16;
    final axleY = top + h * 0.80;
    final bodyBottom = axleY;

    final body = Paint()
      ..color = vehicle.color
      ..style = PaintingStyle.fill;
    final outline = Paint()
      ..color = Colors.black.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = h * 0.03;
    final glass = Paint()..color = Colors.white.withValues(alpha: 0.85);
    final tyre = Paint()..color = const Color(0xFF212121);
    final hub = Paint()..color = const Color(0xFFBDBDBD);

    final path = Path();
    switch (vehicle.shape) {
      case VehicleShape.sportsCar:
        _lowProfile(
          path,
          left,
          top,
          w,
          h,
          bodyBottom,
          roofTopFrac: 0.42,
          roofStartFrac: 0.34,
          roofEndFrac: 0.66,
          hoodFrac: 0.10,
          bootFrac: 0.10,
        );
        break;
      case VehicleShape.sedan:
        _lowProfile(
          path,
          left,
          top,
          w,
          h,
          bodyBottom,
          roofTopFrac: 0.30,
          roofStartFrac: 0.30,
          roofEndFrac: 0.70,
          hoodFrac: 0.14,
          bootFrac: 0.16,
        );
        break;
      case VehicleShape.suv:
        _boxy(
          path,
          left,
          top,
          w,
          h,
          bodyBottom,
          roofTopFrac: 0.20,
          cabStartFrac: 0.16,
          noseSlopeFrac: 0.10,
        );
        break;
      case VehicleShape.van:
        _boxy(
          path,
          left,
          top,
          w,
          h,
          bodyBottom,
          roofTopFrac: 0.14,
          cabStartFrac: 0.06,
          noseSlopeFrac: 0.06,
        );
        break;
      case VehicleShape.pickup:
        _pickup(path, left, top, w, h, bodyBottom);
        break;
      case VehicleShape.truck:
        _truck(path, left, top, w, h, bodyBottom);
        break;
    }

    canvas.drawPath(path, body);
    canvas.drawPath(path, outline);

    // Windows: a simple glass band near the top of the cabin.
    final glassRect = Rect.fromLTWH(
      left + w * 0.30,
      top + h * 0.24,
      w * 0.40,
      h * 0.20,
    );
    if (vehicle.shape != VehicleShape.truck &&
        vehicle.shape != VehicleShape.pickup) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(glassRect, Radius.circular(h * 0.04)),
        glass,
      );
    }

    // Wheels.
    final wheel1 = Offset(left + w * 0.26, axleY);
    final wheel2 = Offset(left + w * 0.76, axleY);
    for (final c in [wheel1, wheel2]) {
      canvas.drawCircle(c, wheelRadius, tyre);
      canvas.drawCircle(c, wheelRadius * 0.45, hub);
    }
  }

  static void _lowProfile(
    Path p,
    double left,
    double top,
    double w,
    double h,
    double bodyBottom, {
    required double roofTopFrac,
    required double roofStartFrac,
    required double roofEndFrac,
    required double hoodFrac,
    required double bootFrac,
  }) {
    final beltline = top + h * 0.55;
    p.moveTo(left + w * hoodFrac, bodyBottom);
    p.lineTo(left + w * hoodFrac, beltline);
    p.lineTo(left + w * roofStartFrac, top + h * roofTopFrac);
    p.lineTo(left + w * roofEndFrac, top + h * roofTopFrac);
    p.lineTo(left + w * (1 - bootFrac), beltline);
    p.lineTo(left + w * (1 - hoodFrac * 0.4), beltline);
    p.lineTo(left + w * (1 - hoodFrac * 0.4), bodyBottom);
    p.close();
  }

  static void _boxy(
    Path p,
    double left,
    double top,
    double w,
    double h,
    double bodyBottom, {
    required double roofTopFrac,
    required double cabStartFrac,
    required double noseSlopeFrac,
  }) {
    p.moveTo(left + w * 0.06, bodyBottom);
    p.lineTo(left + w * 0.06, top + h * 0.50);
    p.lineTo(left + w * (0.06 + noseSlopeFrac), top + h * roofTopFrac);
    p.lineTo(left + w * 0.94, top + h * roofTopFrac);
    p.lineTo(left + w * 0.94, bodyBottom);
    p.close();
  }

  static void _pickup(
    Path p,
    double left,
    double top,
    double w,
    double h,
    double bodyBottom,
  ) {
    final cabTop = top + h * 0.24;
    final bedTop = top + h * 0.52;
    p.moveTo(left + w * 0.06, bodyBottom);
    p.lineTo(left + w * 0.06, top + h * 0.50);
    p.lineTo(left + w * 0.14, cabTop);
    p.lineTo(left + w * 0.46, cabTop);
    p.lineTo(left + w * 0.50, bedTop);
    p.lineTo(left + w * 0.94, bedTop);
    p.lineTo(left + w * 0.94, bodyBottom);
    p.close();
  }

  static void _truck(
    Path p,
    double left,
    double top,
    double w,
    double h,
    double bodyBottom,
  ) {
    final cabTop = top + h * 0.20;
    final boxTop = top + h * 0.10;
    // Tractor cab (front) + tall box trailer (rear).
    p.moveTo(left + w * 0.04, bodyBottom);
    p.lineTo(left + w * 0.04, top + h * 0.46);
    p.lineTo(left + w * 0.10, cabTop);
    p.lineTo(left + w * 0.30, cabTop);
    p.lineTo(left + w * 0.30, boxTop);
    p.lineTo(left + w * 0.96, boxTop);
    p.lineTo(left + w * 0.96, bodyBottom);
    p.close();
  }
}
