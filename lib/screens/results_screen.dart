import 'package:flutter/material.dart';

import '../models/level.dart';
import '../models/session.dart';
import '../widgets/stat_tile.dart';

/// Shown at the end of a session.
class ResultsScreen extends StatelessWidget {
  const ResultsScreen({
    super.key,
    required this.session,
    required this.level,
    required this.leveledUp,
  });

  final TrainingSession session;
  final Level level;
  final bool leveledUp;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Session complete'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              Icon(Icons.emoji_events, size: 64, color: scheme.primary),
              const SizedBox(height: 8),
              Text(
                'Nice work',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: StatTile(
                      label: 'Threshold',
                      value: session.thresholdMs.round().toString(),
                      unit: 'ms',
                      icon: Icons.bolt,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatTile(
                      label: 'Accuracy',
                      value: (session.accuracy * 100).round().toString(),
                      unit: '%',
                      icon: Icons.check_circle_outline,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatTile(
                      label: 'Trials',
                      value: session.trials.toString(),
                      icon: Icons.repeat,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (leveledUp)
                Card(
                  color: scheme.tertiaryContainer,
                  child: ListTile(
                    leading: Icon(Icons.trending_up, color: scheme.primary),
                    title: const Text('Level up!'),
                    subtitle: Text(
                      'You have advanced to level ${level.index + 1}.',
                    ),
                  ),
                )
              else
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.flag_outlined),
                    title: Text(
                      'Target for level ${level.index}: '
                      '${level.targetThresholdMs.round()} ms',
                    ),
                    subtitle: Text(
                      session.thresholdMs <= level.targetThresholdMs
                          ? 'Target met.'
                          : 'Beat the target to advance a level.',
                    ),
                  ),
                ),
              const Spacer(),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                ),
                child: const Text('Done'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
