import 'package:double_decision/game/staircase.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Staircase', () {
    test('does not step down until nDown consecutive correct', () {
      final s = Staircase(startMs: 400, nDown: 3, stepDownFactor: 0.5);
      s.record(correct: true);
      expect(s.exposureMs, 400, reason: '1 correct: no change');
      s.record(correct: true);
      expect(s.exposureMs, 400, reason: '2 correct: no change');
      s.record(correct: true);
      expect(s.exposureMs, 200, reason: '3 correct: one step down');
    });

    test('a single error steps up (makes it easier)', () {
      final s = Staircase(startMs: 200, stepUpFactor: 2.0);
      s.record(correct: false);
      expect(s.exposureMs, 400);
    });

    test('consecutive-correct counter resets on an error', () {
      final s = Staircase(startMs: 400, nDown: 3, stepDownFactor: 0.5);
      s.record(correct: true);
      s.record(correct: true);
      s.record(correct: false); // resets streak, steps up
      final afterError = s.exposureMs;
      s.record(correct: true);
      s.record(correct: true);
      expect(
        s.exposureMs,
        afterError,
        reason: 'only 2 correct since reset: still no step down',
      );
    });

    test('exposure is clamped to [minMs, maxMs]', () {
      final s = Staircase(
        startMs: 100,
        minMs: 50,
        maxMs: 150,
        stepUpFactor: 10,
        stepDownFactor: 0.01,
        nDown: 1,
      );
      s.record(correct: false);
      expect(s.exposureMs, 150);
      s.record(correct: true);
      expect(s.exposureMs, 50);
    });

    test('threshold falls back to current exposure with too few reversals', () {
      final s = Staircase(startMs: 300);
      expect(s.threshold(), 300);
    });

    test('records reversals when direction changes', () {
      final s = Staircase(
        startMs: 400,
        nDown: 1,
        stepDownFactor: 0.5,
        stepUpFactor: 2.0,
      );
      // down, down, up -> first up is a reversal
      s.record(correct: true); // down -> 200 (first move, not a reversal)
      s.record(correct: true); // down -> 100
      s.record(correct: false); // up -> reversal recorded at 100
      expect(s.reversals, isNotEmpty);
    });
  });
}
