import 'vehicle.dart';

/// The eight radial positions ("spokes") at which the peripheral sign can
/// appear. The player reports the *direction* of the target sign; eccentricity
/// (distance) varies but is not part of the response, mirroring the classic
/// Useful Field of View localisation task.
enum SpokeDirection {
  north,
  northEast,
  east,
  southEast,
  south,
  southWest,
  west,
  northWest;

  /// Angle in radians measured clockwise from straight up (screen-space, where
  /// +y points down).
  double get angle => index * (3.141592653589793 / 4);
}

/// A fully specified trial: everything needed to render the flash and to score
/// the two responses.
class Trial {
  Trial({
    required this.target,
    required this.foil,
    required this.targetOnLeft,
    required this.signDirection,
    required this.signEccentricity,
    required this.distractorDirections,
    required this.backgroundSeed,
    required this.backgroundComplexity,
  });

  /// The vehicle actually flashed in the centre.
  final Vehicle target;

  /// The alternative shown as the other choice in the response step.
  final Vehicle foil;

  /// Whether [target] is offered as the left choice button (randomised so the
  /// correct answer isn't always on the same side).
  final bool targetOnLeft;

  /// Direction of the real Route 66 sign.
  final SpokeDirection signDirection;

  /// Distance of the target sign from centre, 0..1 of available radius.
  final double signEccentricity;

  /// Directions occupied by decoy signs (never includes [signDirection]).
  final List<SpokeDirection> distractorDirections;

  /// Seed used to lay out procedural background clutter deterministically.
  final int backgroundSeed;

  /// 0..1 background clutter for this trial's level.
  final double backgroundComplexity;

  /// True when both responses are correct.
  bool isCorrect(Vehicle vehicleAnswer, SpokeDirection directionAnswer) =>
      vehicleAnswer == target && directionAnswer == signDirection;
}

/// The outcome of a single completed trial.
class TrialResult {
  TrialResult({
    required this.vehicleCorrect,
    required this.directionCorrect,
    required this.exposureMs,
  });

  final bool vehicleCorrect;
  final bool directionCorrect;
  final double exposureMs;

  bool get bothCorrect => vehicleCorrect && directionCorrect;
}
