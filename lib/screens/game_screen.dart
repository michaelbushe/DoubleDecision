import 'package:flutter/material.dart';

import '../game/game_controller.dart';
import '../models/level.dart';
import '../models/trial.dart';
import '../models/vehicle.dart';
import '../rendering/scene_painter.dart';
import '../rendering/vehicle_shapes.dart';
import '../storage/stats_repository.dart';
import '../widgets/radial_selector.dart';
import 'results_screen.dart';

/// The play surface. Owns a [GameController] and renders the current phase.
class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.repository,
    required this.level,
    required this.isBooster,
  });

  final StatsRepository repository;
  final Level level;
  final bool isBooster;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final GameController _controller;
  SpokeDirection? _chosenDirection;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _controller = GameController(
      level: widget.level,
      isBooster: widget.isBooster,
    )..addListener(_onPhaseChange);
    _controller.start();
  }

  void _onPhaseChange() {
    if (_controller.phase == GamePhase.respondVehicle) {
      _chosenDirection = null;
    }
    if (_controller.phase == GamePhase.finished && !_navigated) {
      _navigated = true;
      _finish();
    }
    if (mounted) setState(() {});
  }

  Future<void> _finish() async {
    final session = _controller.buildSession();
    await widget.repository.addSession(session);

    // Advance a level when the session threshold beats this level's target.
    var leveledUp = false;
    if (session.thresholdMs <= widget.level.targetThresholdMs &&
        widget.level.index < Level.count) {
      await widget.repository.setCurrentLevel(widget.level.index + 1);
      leveledUp = true;
    }

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ResultsScreen(
          session: session,
          level: widget.level,
          leveledUp: leveledUp,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.removeListener(_onPhaseChange);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final trial = _controller.trial;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(controller: _controller, onQuit: () => _confirmQuit()),
            Expanded(
              child: trial == null
                  ? const SizedBox.shrink()
                  : _buildPhase(context, trial, dark),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhase(BuildContext context, Trial trial, bool dark) {
    switch (_controller.phase) {
      case GamePhase.fixation:
        return _scene(trial, SceneMode.fixation, dark);
      case GamePhase.stimulus:
        return _scene(trial, SceneMode.stimulus, dark);
      case GamePhase.mask:
        return _scene(trial, SceneMode.mask, dark);
      case GamePhase.respondVehicle:
        return _VehicleResponse(
          trial: trial,
          onSelected: _controller.answerVehicle,
        );
      case GamePhase.respondDirection:
        return _DirectionResponse(
          enabled: true,
          onSelected: (d) {
            _chosenDirection = d;
            _controller.answerDirection(d);
          },
        );
      case GamePhase.feedback:
        return _DirectionResponse(
          enabled: false,
          correct: trial.signDirection,
          chosen: _chosenDirection,
          banner: _FeedbackBanner(
            vehicleCorrect: _controller.lastVehicleCorrect,
            directionCorrect: _controller.lastDirectionCorrect,
          ),
          onSelected: (_) {},
        );
      case GamePhase.finished:
        return const Center(child: CircularProgressIndicator());
    }
  }

  Widget _scene(Trial trial, SceneMode mode, bool dark) => CustomPaint(
    painter: ScenePainter(trial: trial, mode: mode, dark: dark),
    child: const SizedBox.expand(),
  );

  Future<void> _confirmQuit() async {
    final quit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('End session?'),
        content: const Text('Your progress in this session will not be saved.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep playing'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('End session'),
          ),
        ],
      ),
    );
    if (quit == true && mounted) Navigator.of(context).pop();
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.controller, required this.onQuit});

  final GameController controller;
  final VoidCallback onQuit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
      child: Row(
        children: [
          IconButton(onPressed: onQuit, icon: const Icon(Icons.close)),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: controller.progress,
                minHeight: 8,
                backgroundColor: scheme.surfaceContainerHighest,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${controller.trialIndex + 1}/${controller.trialsPerSession}',
            style: TextStyle(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// The central-decision response: pick which vehicle was flashed.
class _VehicleResponse extends StatelessWidget {
  const _VehicleResponse({required this.trial, required this.onSelected});

  final Trial trial;
  final ValueChanged<Vehicle> onSelected;

  @override
  Widget build(BuildContext context) {
    final left = trial.targetOnLeft ? trial.target : trial.foil;
    final right = trial.targetOnLeft ? trial.foil : trial.target;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(
            'Which vehicle did you see?',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: _VehicleChoice(
                    vehicle: left,
                    onTap: () => onSelected(left),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _VehicleChoice(
                    vehicle: right,
                    onTap: () => onSelected(right),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VehicleChoice extends StatelessWidget {
  const _VehicleChoice({required this.vehicle, required this.onTap});

  final Vehicle vehicle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: CustomPaint(
            painter: _VehiclePreviewPainter(vehicle),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

class _VehiclePreviewPainter extends CustomPainter {
  _VehiclePreviewPainter(this.vehicle);

  final Vehicle vehicle;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(
      0,
      size.height * 0.1,
      size.width,
      size.height * 0.8,
    );
    VehicleShapes.paint(canvas, rect, vehicle);
  }

  @override
  bool shouldRepaint(covariant _VehiclePreviewPainter old) =>
      old.vehicle != vehicle;
}

/// The peripheral-decision response (and its feedback state).
class _DirectionResponse extends StatelessWidget {
  const _DirectionResponse({
    required this.enabled,
    required this.onSelected,
    this.correct,
    this.chosen,
    this.banner,
  });

  final bool enabled;
  final ValueChanged<SpokeDirection> onSelected;
  final SpokeDirection? correct;
  final SpokeDirection? chosen;
  final Widget? banner;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(
            banner != null ? '' : 'Where was the Route 66 sign?',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          ?banner,
          const SizedBox(height: 8),
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: RadialSelector(
                  enabled: enabled,
                  onSelected: onSelected,
                  correct: correct,
                  chosen: chosen,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeedbackBanner extends StatelessWidget {
  const _FeedbackBanner({
    required this.vehicleCorrect,
    required this.directionCorrect,
  });

  final bool vehicleCorrect;
  final bool directionCorrect;

  @override
  Widget build(BuildContext context) {
    final both = vehicleCorrect && directionCorrect;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Text(
          both
              ? 'Both correct!'
              : (vehicleCorrect || directionCorrect)
              ? 'Close — one right'
              : 'Not this time',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: both ? scheme.primary : scheme.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _Chip(label: 'Vehicle', ok: vehicleCorrect),
            const SizedBox(width: 12),
            _Chip(label: 'Location', ok: directionCorrect),
          ],
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.ok});

  final String label;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: ok ? scheme.primaryContainer : scheme.errorContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            ok ? Icons.check : Icons.close,
            size: 16,
            color: ok ? scheme.onPrimaryContainer : scheme.onErrorContainer,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: ok ? scheme.onPrimaryContainer : scheme.onErrorContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
