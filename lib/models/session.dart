/// A completed training session.
///
/// The score that matters is [thresholdMs] — the adaptive exposure threshold in
/// milliseconds. Lower is better: it means the player could correctly identify
/// the vehicle and locate the sign from a briefer glimpse.
class TrainingSession {
  TrainingSession({
    required this.startedAtMs,
    required this.level,
    required this.trials,
    required this.thresholdMs,
    required this.accuracy,
    required this.durationMs,
    this.isBooster = false,
  });

  /// Wall-clock start time as epoch milliseconds (stored, not derived, so
  /// results are deterministic and serialisable).
  final int startedAtMs;

  /// Level played.
  final int level;

  /// Number of trials completed.
  final int trials;

  /// Adaptive exposure threshold reached (ms, lower is better).
  final double thresholdMs;

  /// Fraction of trials with both responses correct, 0..1.
  final double accuracy;

  /// How long the session took (ms).
  final int durationMs;

  /// Whether this session was played as part of a booster block.
  final bool isBooster;

  Map<String, dynamic> toJson() => {
    'startedAtMs': startedAtMs,
    'level': level,
    'trials': trials,
    'thresholdMs': thresholdMs,
    'accuracy': accuracy,
    'durationMs': durationMs,
    'isBooster': isBooster,
  };

  factory TrainingSession.fromJson(Map<String, dynamic> json) =>
      TrainingSession(
        startedAtMs: (json['startedAtMs'] as num).toInt(),
        level: (json['level'] as num).toInt(),
        trials: (json['trials'] as num).toInt(),
        thresholdMs: (json['thresholdMs'] as num).toDouble(),
        accuracy: (json['accuracy'] as num).toDouble(),
        durationMs: (json['durationMs'] as num).toInt(),
        isBooster: json['isBooster'] as bool? ?? false,
      );
}
