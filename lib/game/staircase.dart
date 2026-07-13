import 'dart:math' as math;

/// Adaptive staircase controlling the scene exposure time.
///
/// Double Decision is *adaptive*: "becoming harder as performance improves".
/// The variable we adapt is the exposure duration — how long the vehicle and
/// sign are visible before the mask. Shorter = harder.
///
/// This is a classic transformed up/down staircase. By default it is
/// **3-down / 1-up**: three consecutive correct responses shorten the exposure
/// by one step; a single error lengthens it. That rule converges on the
/// exposure duration a player gets right about 79% of the time — a stable,
/// personalised threshold. The threshold is the geometric mean of the exposure
/// values at recent *reversals* (points where the staircase changed direction),
/// which is the standard, low-variance threshold estimate.
class Staircase {
  Staircase({
    double startMs = 400,
    this.minMs = 16,
    this.maxMs = 900,
    this.nDown = 3,
    this.stepDownFactor = 0.85,
    this.stepUpFactor = 1.25,
  }) : _exposureMs = startMs.clamp(minMs, maxMs);

  final double minMs;
  final double maxMs;

  /// Consecutive correct answers required to step down (harder).
  final int nDown;

  /// Multiplicative step applied when going down (harder) / up (easier).
  final double stepDownFactor;
  final double stepUpFactor;

  double _exposureMs;
  int _consecutiveCorrect = 0;
  int _lastDirection = 0; // -1 harder, +1 easier, 0 none yet
  final List<double> _reversals = [];

  /// Current exposure duration in milliseconds.
  double get exposureMs => _exposureMs;

  /// Reversal exposure values recorded so far (read-only view).
  List<double> get reversals => List.unmodifiable(_reversals);

  /// Records the outcome of a trial and updates the exposure time.
  ///
  /// A trial counts as [correct] only when *both* the central (vehicle) and
  /// peripheral (sign location) responses were right — that is the "double"
  /// in Double Decision.
  void record({required bool correct}) {
    int direction = 0;
    if (correct) {
      _consecutiveCorrect++;
      if (_consecutiveCorrect >= nDown) {
        _consecutiveCorrect = 0;
        direction = -1; // step down: make it harder
      }
    } else {
      _consecutiveCorrect = 0;
      direction = 1; // step up: make it easier
    }

    if (direction == 0) return;

    // A reversal is a change of direction; the first move has no prior
    // direction and so is not a reversal.
    if (_lastDirection != 0 && direction != _lastDirection) {
      _reversals.add(_exposureMs);
    }
    _lastDirection = direction;

    final factor = direction < 0 ? stepDownFactor : stepUpFactor;
    _exposureMs = (_exposureMs * factor).clamp(minMs, maxMs);
  }

  /// The best (lowest) threshold estimate available.
  ///
  /// Uses the geometric mean of the last [nReversals] reversals, ignoring the
  /// first two (which are typically noisy). Falls back to the current exposure
  /// while too few reversals have accumulated.
  double threshold({int nReversals = 6}) {
    if (_reversals.length < 4) return _exposureMs;
    final usable = _reversals.length <= 2 ? _reversals : _reversals.sublist(2);
    final tail = usable.length > nReversals
        ? usable.sublist(usable.length - nReversals)
        : usable;
    if (tail.isEmpty) return _exposureMs;
    final sumLogs = tail.fold<double>(0, (s, v) => s + math.log(v));
    return math.exp(sumLogs / tail.length);
  }
}
