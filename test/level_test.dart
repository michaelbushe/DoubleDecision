import 'package:double_decision/models/level.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('level 1 has no distractors and the easiest target', () {
    final l = Level.forIndex(1);
    expect(l.distractorCount, 0);
    expect(l.vehicleSimilarity, 0.0);
    expect(l.backgroundComplexity, 0.0);
    expect(l.targetThresholdMs, 240);
  });

  test('difficulty rises monotonically with level index', () {
    Level? prev;
    for (var i = 1; i <= Level.count; i++) {
      final l = Level.forIndex(i);
      if (prev != null) {
        expect(l.distractorCount, greaterThanOrEqualTo(prev.distractorCount));
        expect(
          l.vehicleSimilarity,
          greaterThanOrEqualTo(prev.vehicleSimilarity),
        );
        expect(
          l.backgroundComplexity,
          greaterThanOrEqualTo(prev.backgroundComplexity),
        );
        expect(l.maxEccentricity, greaterThanOrEqualTo(prev.maxEccentricity));
        // Threshold target gets tighter (smaller) as levels rise.
        expect(l.targetThresholdMs, lessThanOrEqualTo(prev.targetThresholdMs));
      }
      prev = l;
    }
  });

  test('index is clamped to the valid range', () {
    expect(Level.forIndex(0).index, 1);
    expect(Level.forIndex(999).index, Level.count);
  });

  test('the top level fills the periphery with distractors', () {
    expect(Level.forIndex(Level.count).distractorCount, 7);
  });
}
