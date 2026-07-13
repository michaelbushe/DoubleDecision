import 'dart:math';

import 'package:flutter/material.dart';

import '../models/level.dart';
import '../models/trial.dart';
import '../models/vehicle.dart';

/// Builds [Trial]s for a given [Level].
///
/// Encapsulates how the four level-controlled difficulty dimensions
/// (distractors, eccentricity, vehicle similarity, background clutter) turn
/// into a concrete trial. Randomness is injectable so trials are reproducible
/// in tests.
class TrialGenerator {
  TrialGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;

  /// Palette of body colours, ordered around the hue wheel so that "distance"
  /// in this list roughly corresponds to perceptual colour difference.
  static const List<Color> _palette = [
    Color(0xFFE53935), // red
    Color(0xFFFB8C00), // orange
    Color(0xFFFDD835), // yellow
    Color(0xFF43A047), // green
    Color(0xFF00ACC1), // cyan
    Color(0xFF1E88E5), // blue
    Color(0xFF8E24AA), // purple
    Color(0xFF6D4C41), // brown
  ];

  Trial generate(Level level) {
    final target = _randomVehicle();
    final foil = _foilFor(target, level.vehicleSimilarity);

    final signDirection =
        SpokeDirection.values[_random.nextInt(SpokeDirection.values.length)];

    // Choose decoy directions from the remaining spokes.
    final remaining =
        SpokeDirection.values.where((d) => d != signDirection).toList()
          ..shuffle(_random);
    final distractors = remaining
        .take(level.distractorCount)
        .toList(growable: false);

    final eccentricity =
        level.minEccentricity +
        _random.nextDouble() * (level.maxEccentricity - level.minEccentricity);

    return Trial(
      target: target,
      foil: foil,
      targetOnLeft: _random.nextBool(),
      signDirection: signDirection,
      signEccentricity: eccentricity,
      distractorDirections: distractors,
      backgroundSeed: _random.nextInt(1 << 31),
      backgroundComplexity: level.backgroundComplexity,
    );
  }

  Vehicle _randomVehicle() => Vehicle(
    shape: VehicleShape.values[_random.nextInt(VehicleShape.values.length)],
    color: _palette[_random.nextInt(_palette.length)],
  );

  /// Produces a foil for [target] whose difference is governed by [similarity]
  /// (0 = very different, 1 = nearly identical).
  ///
  /// At low similarity the foil differs in both silhouette and colour and by a
  /// large amount; as similarity rises the differences shrink until, at the
  /// top, the foil is an adjacent silhouette in a neighbouring colour.
  Vehicle _foilFor(Vehicle target, double similarity) {
    final shapeCount = VehicleShape.values.length;
    final colorCount = _palette.length;

    // Larger separation when vehicles should be *different* (low similarity).
    final maxShapeStep = 1 + ((shapeCount - 2) * (1 - similarity)).round();
    final maxColorStep = 1 + ((colorCount - 2) * (1 - similarity)).round();

    var shapeStep = 1 + _random.nextInt(maxShapeStep);
    if (_random.nextBool()) shapeStep = -shapeStep;
    final shapeIndex = (target.shape.index + shapeStep) % shapeCount;
    final foilShape =
        VehicleShape.values[(shapeIndex + shapeCount) % shapeCount];

    // At high similarity keep the same colour so the decision rests on
    // silhouette alone; otherwise offset the colour.
    Color foilColor = target.color;
    if (similarity < 0.75 || foilShape == target.shape) {
      final targetColorIndex = _palette.indexOf(target.color);
      var colorStep = 1 + _random.nextInt(maxColorStep);
      if (_random.nextBool()) colorStep = -colorStep;
      final ci = (targetColorIndex + colorStep + colorCount) % colorCount;
      foilColor = _palette[ci];
    }

    var foil = Vehicle(shape: foilShape, color: foilColor);
    // Guarantee the foil is never identical to the target.
    if (foil == target) {
      foil = Vehicle(
        shape: VehicleShape.values[(target.shape.index + 1) % shapeCount],
        color: target.color,
      );
    }
    return foil;
  }
}
