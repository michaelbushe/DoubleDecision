import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/trial.dart';
import 'sign_painter.dart';
import 'vehicle_shapes.dart';

/// What the scene surface should currently show.
enum SceneMode {
  /// A central fixation cross on a neutral field.
  fixation,

  /// The full flashed scene: vehicle + target sign + distractors + clutter.
  stimulus,

  /// A visual mask that overwrites the afterimage.
  mask,

  /// Nothing (used between phases).
  blank,
}

/// Paints the Double Decision play field for a single [Trial].
class ScenePainter extends CustomPainter {
  ScenePainter({required this.trial, required this.mode, required this.dark});

  final Trial trial;
  final SceneMode mode;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final bg = dark ? const Color(0xFF10151C) : const Color(0xFFEDEFF3);
    canvas.drawRect(Offset.zero & size, Paint()..color = bg);

    switch (mode) {
      case SceneMode.blank:
        return;
      case SceneMode.fixation:
        _drawClutter(canvas, size, trial.backgroundComplexity * 0.5);
        _drawFixation(canvas, size);
        return;
      case SceneMode.mask:
        _drawMask(canvas, size);
        return;
      case SceneMode.stimulus:
        break;
    }

    _drawClutter(canvas, size, trial.backgroundComplexity);

    final center = size.center(Offset.zero);
    // Available radius for placing signs, leaving room for the sign glyph.
    final signSize = size.shortestSide * 0.12;
    final maxRadius = size.shortestSide * 0.5 - signSize;

    // Distractors first (behind, though they don't overlap the target spoke).
    var v = 0;
    for (final dir in trial.distractorDirections) {
      final pos = _spokeOffset(center, dir, trial.signEccentricity, maxRadius);
      SignPainter.paintDistractor(canvas, pos, signSize, v++);
    }

    // Central vehicle.
    final vehicleBox = Rect.fromCenter(
      center: center,
      width: size.shortestSide * 0.34,
      height: size.shortestSide * 0.20,
    );
    VehicleShapes.paint(canvas, vehicleBox, trial.target);

    // Target sign.
    final target = _spokeOffset(
      center,
      trial.signDirection,
      trial.signEccentricity,
      maxRadius,
    );
    SignPainter.paintRoute66(canvas, target, signSize);
  }

  Offset _spokeOffset(
    Offset center,
    SpokeDirection dir,
    double eccentricity,
    double maxRadius,
  ) {
    final r = maxRadius * eccentricity.clamp(0.0, 1.0);
    final a = dir.angle; // clockwise from up
    return center.translate(r * math.sin(a), -r * math.cos(a));
  }

  void _drawFixation(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final arm = size.shortestSide * 0.03;
    final p = Paint()
      ..color = dark ? Colors.white70 : Colors.black54
      ..strokeWidth = size.shortestSide * 0.008
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(c.translate(-arm, 0), c.translate(arm, 0), p);
    canvas.drawLine(c.translate(0, -arm), c.translate(0, arm), p);
  }

  void _drawMask(Canvas canvas, Size size) {
    // A deterministic checkerboard-noise mask keyed off the trial seed.
    final rng = math.Random(trial.backgroundSeed ^ 0x5f3759df);
    final cell = size.shortestSide * 0.05;
    final cols = (size.width / cell).ceil();
    final rows = (size.height / cell).ceil();
    for (var y = 0; y < rows; y++) {
      for (var x = 0; x < cols; x++) {
        final g = rng.nextDouble();
        final paint = Paint()
          ..color = Color.fromRGBO(
            (g * 255).round(),
            (g * 255).round(),
            (g * 255).round(),
            0.9,
          );
        canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, cell, cell), paint);
      }
    }
  }

  void _drawClutter(Canvas canvas, Size size, double complexity) {
    if (complexity <= 0) return;
    final rng = math.Random(trial.backgroundSeed);
    final count = (complexity * 60).round();
    final base = dark ? Colors.white : Colors.black;
    for (var i = 0; i < count; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height;
      final r = size.shortestSide * (0.01 + rng.nextDouble() * 0.03);
      final paint = Paint()
        ..color = base.withValues(alpha: 0.04 + rng.nextDouble() * 0.06);
      if (rng.nextBool()) {
        canvas.drawCircle(Offset(x, y), r, paint);
      } else {
        canvas.drawRect(
          Rect.fromCenter(center: Offset(x, y), width: r * 2, height: r * 2),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant ScenePainter old) =>
      old.mode != mode || old.trial != trial || old.dark != dark;
}
