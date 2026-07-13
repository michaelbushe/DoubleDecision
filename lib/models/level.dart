import 'dart:math' as math;

/// A difficulty level for the Double Decision task.
///
/// The original exercise makes the task harder along five independent
/// dimensions (see the New Scientist / BrainHQ descriptions of the ACTIVE
/// study exercise):
///
///  1. **Exposure time** — how long the scene is shown before it is masked.
///     This is handled *within* a level by the adaptive [Staircase]; it is not
///     stored here.
///  2. **Peripheral distractors** — decoy road signs that appear alongside the
///     real Route 66 target sign.
///  3. **Eccentricity** — how far from the centre the target sign appears. The
///     sign "moves from closer to the centre to farther out", expanding the
///     useful field of view.
///  4. **Central similarity** — how similar the two candidate vehicles are,
///     making the central which-vehicle decision harder.
///  5. **Background complexity** — how busy/cluttered the background is.
///
/// A [Level] captures dimensions 2–5. Levels are generated deterministically
/// from an index so the progression is smooth and reproducible.
class Level {
  const Level({
    required this.index,
    required this.distractorCount,
    required this.minEccentricity,
    required this.maxEccentricity,
    required this.vehicleSimilarity,
    required this.backgroundComplexity,
    required this.targetThresholdMs,
  });

  /// 1-based level number.
  final int index;

  /// Number of decoy signs shown in the periphery in addition to the target.
  final int distractorCount;

  /// Radial distance of the target sign from centre, as a fraction of the
  /// available radius (0 = centre, 1 = edge). A random value in
  /// [minEccentricity, maxEccentricity] is chosen per trial.
  final double minEccentricity;
  final double maxEccentricity;

  /// 0 = the two candidate vehicles are maximally different (e.g. sports car
  /// vs. truck, contrasting colours); 1 = nearly identical.
  final double vehicleSimilarity;

  /// 0 = plain background; 1 = highly cluttered background.
  final double backgroundComplexity;

  /// The staircase threshold (in milliseconds) a player must reach on this
  /// level to advance to the next one. Lower is better/faster.
  final double targetThresholdMs;

  /// Total number of levels in the progression.
  static const int count = 20;

  /// Builds level [index] (1-based) by smoothly interpolating each difficulty
  /// dimension across the full progression.
  factory Level.forIndex(int index) {
    final i = index.clamp(1, count);
    // t goes 0 -> 1 across the whole ladder.
    final t = (i - 1) / (count - 1);

    // Distractors are introduced only after the first few levels ("at first
    // the road sign is alone in the periphery"), then ramp up to 7 (filling the
    // remaining spokes of an 8-position layout).
    final distractors = i <= 2
        ? 0
        : math.min(7, ((i - 2) * 7 / (count - 2)).round());

    return Level(
      index: i,
      distractorCount: distractors,
      // Sign starts near the centre and pushes outward.
      minEccentricity: _lerp(0.30, 0.72, t),
      maxEccentricity: _lerp(0.45, 0.95, t),
      // Vehicles start very different and become more alike.
      vehicleSimilarity: _lerp(0.0, 0.9, t),
      backgroundComplexity: _lerp(0.0, 1.0, t),
      // Target threshold tightens from a relaxed 240 ms down to a demanding
      // 40 ms as levels increase.
      targetThresholdMs: _lerp(240, 40, t),
    );
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;
}
