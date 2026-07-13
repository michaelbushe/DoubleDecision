import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/level.dart';
import '../models/session.dart';
import '../models/trial.dart';
import '../models/vehicle.dart';
import 'staircase.dart';
import 'trial_generator.dart';

/// The phases a single trial moves through.
enum GamePhase {
  /// A central fixation cross is shown to draw the eyes to the centre.
  fixation,

  /// The scene (vehicle + sign(s) + background) is flashed for the exposure
  /// time set by the staircase.
  stimulus,

  /// A brief visual mask replaces the scene, stopping the eye from "reading"
  /// a lingering afterimage.
  mask,

  /// Waiting for the player to pick which vehicle they saw.
  respondVehicle,

  /// Waiting for the player to tap where the sign appeared.
  respondDirection,

  /// Correct/incorrect feedback before the next trial.
  feedback,

  /// The session is over.
  finished,
}

/// Runs one training session: a sequence of trials whose exposure time is
/// governed by an adaptive [Staircase]. Exposed as a [ChangeNotifier] so the
/// UI can rebuild on each phase change.
class GameController extends ChangeNotifier {
  GameController({
    required this.level,
    required this.isBooster,
    this.trialsPerSession = 24,
    Staircase? staircase,
    TrialGenerator? generator,
    DateTime Function()? clock,
  }) : staircase = staircase ?? Staircase(),
       _generator = generator ?? TrialGenerator(),
       _clock = clock ?? DateTime.now;

  final Level level;
  final bool isBooster;
  final int trialsPerSession;
  final Staircase staircase;
  final TrialGenerator _generator;
  final DateTime Function() _clock;

  // Timings for the non-adaptive phases (milliseconds).
  static const int fixationMs = 700;
  static const int maskMs = 150;
  static const int feedbackMs = 650;

  GamePhase _phase = GamePhase.fixation;
  GamePhase get phase => _phase;

  Trial? _trial;
  Trial? get trial => _trial;

  int _trialIndex = 0;
  int get trialIndex => _trialIndex;

  double _currentExposureMs = 0;

  /// Exposure time (ms) used for the trial currently on screen.
  double get currentExposureMs => _currentExposureMs;

  Vehicle? _vehicleAnswer;

  bool _lastVehicleCorrect = false;
  bool _lastDirectionCorrect = false;
  bool get lastVehicleCorrect => _lastVehicleCorrect;
  bool get lastDirectionCorrect => _lastDirectionCorrect;
  bool get lastBothCorrect => _lastVehicleCorrect && _lastDirectionCorrect;

  final List<TrialResult> results = [];

  Timer? _timer;
  int? _startedAtMs;
  bool _disposed = false;

  /// Fraction of the session completed, 0..1.
  double get progress => _trialIndex / trialsPerSession;

  /// Begins the session.
  void start() {
    _startedAtMs = _clock().millisecondsSinceEpoch;
    _beginTrial();
  }

  void _beginTrial() {
    _trial = _generator.generate(level);
    _currentExposureMs = staircase.exposureMs;
    _vehicleAnswer = null;
    _setPhase(GamePhase.fixation);
    _schedule(fixationMs, () {
      _setPhase(GamePhase.stimulus);
      _schedule(_currentExposureMs.round(), () {
        _setPhase(GamePhase.mask);
        _schedule(maskMs, () => _setPhase(GamePhase.respondVehicle));
      });
    });
  }

  /// Player picks the vehicle they believe they saw.
  void answerVehicle(Vehicle choice) {
    if (_phase != GamePhase.respondVehicle) return;
    _vehicleAnswer = choice;
    _setPhase(GamePhase.respondDirection);
  }

  /// Player taps the spoke where they believe the sign appeared.
  void answerDirection(SpokeDirection choice) {
    if (_phase != GamePhase.respondDirection || _trial == null) return;
    final trial = _trial!;
    _lastVehicleCorrect = _vehicleAnswer == trial.target;
    _lastDirectionCorrect = choice == trial.signDirection;

    results.add(
      TrialResult(
        vehicleCorrect: _lastVehicleCorrect,
        directionCorrect: _lastDirectionCorrect,
        exposureMs: _currentExposureMs,
      ),
    );
    staircase.record(correct: lastBothCorrect);

    _setPhase(GamePhase.feedback);
    _schedule(feedbackMs, () {
      _trialIndex++;
      if (_trialIndex >= trialsPerSession) {
        _setPhase(GamePhase.finished);
      } else {
        _beginTrial();
      }
    });
  }

  /// Builds the [TrainingSession] describing this run. Call after [phase]
  /// reaches [GamePhase.finished].
  TrainingSession buildSession() {
    final correct = results.where((r) => r.bothCorrect).length;
    final accuracy = results.isEmpty ? 0.0 : correct / results.length;
    final now = _clock().millisecondsSinceEpoch;
    return TrainingSession(
      startedAtMs: _startedAtMs ?? now,
      level: level.index,
      trials: results.length,
      thresholdMs: staircase.threshold(),
      accuracy: accuracy,
      durationMs: now - (_startedAtMs ?? now),
      isBooster: isBooster,
    );
  }

  void _setPhase(GamePhase phase) {
    if (_disposed) return;
    _phase = phase;
    notifyListeners();
  }

  void _schedule(int ms, void Function() action) {
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: ms), () {
      if (!_disposed) action();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
