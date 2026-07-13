import 'dart:math';

import 'package:double_decision/game/trial_generator.dart';
import 'package:double_decision/models/level.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('generated trials are internally consistent across all levels', () {
    final gen = TrialGenerator(random: Random(42));
    for (var i = 1; i <= Level.count; i++) {
      final level = Level.forIndex(i);
      for (var n = 0; n < 50; n++) {
        final t = gen.generate(level);

        // Foil is never identical to the target (the central decision must be
        // answerable).
        expect(
          t.foil == t.target,
          isFalse,
          reason: 'level $i: foil equals target',
        );

        // The right number of distractors, none on the target's spoke, all
        // distinct.
        expect(t.distractorDirections.length, level.distractorCount);
        expect(t.distractorDirections.contains(t.signDirection), isFalse);
        expect(
          t.distractorDirections.toSet().length,
          t.distractorDirections.length,
        );

        // Eccentricity within the level's configured band.
        expect(
          t.signEccentricity,
          inInclusiveRange(level.minEccentricity, level.maxEccentricity),
        );
      }
    }
  });

  test('is reproducible for a fixed seed', () {
    final a = TrialGenerator(random: Random(7)).generate(Level.forIndex(5));
    final b = TrialGenerator(random: Random(7)).generate(Level.forIndex(5));
    expect(a.target, b.target);
    expect(a.signDirection, b.signDirection);
    expect(a.signEccentricity, b.signEccentricity);
  });
}

Matcher inInclusiveRange(num low, num high) =>
    predicate<num>((v) => v >= low && v <= high, 'in [$low, $high]');
