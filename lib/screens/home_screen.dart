import 'package:flutter/material.dart';

import '../models/level.dart';
import '../models/program.dart';
import '../storage/stats_repository.dart';
import '../widgets/stat_tile.dart';
import 'about_screen.dart';
import 'game_screen.dart';
import 'program_screen.dart';
import 'progress_screen.dart';

/// The dashboard: shows where the user is in the protocol and starts sessions.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.repository});

  final StatsRepository repository;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: repository,
      builder: (context, _) {
        final sessions = repository.sessions();
        final status = const TrainingProgram().status(
          sessions,
          DateTime.now().millisecondsSinceEpoch,
        );
        final level = repository.currentLevel();
        final best = repository.bestThresholdMs();
        final streak = repository.trainingDayStreak();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Double Decision'),
            actions: [
              IconButton(
                tooltip: 'About & science',
                icon: const Icon(Icons.info_outline),
                onPressed: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const AboutScreen())),
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _ProgramCard(status: status),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: StatTile(
                        label: 'Best threshold',
                        value: best == null ? '—' : best.round().toString(),
                        unit: best == null ? null : 'ms',
                        icon: Icons.bolt,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatTile(
                        label: 'Level',
                        value: '$level',
                        unit: 'of ${Level.count}',
                        icon: Icons.stairs,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatTile(
                        label: 'Day streak',
                        value: '$streak',
                        icon: Icons.local_fire_department,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => _startSession(
                    context,
                    level,
                    isBooster: status.nextSessionIsBooster,
                  ),
                  icon: const Icon(Icons.play_arrow_rounded, size: 28),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(64),
                    textStyle: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  label: Text(
                    status.nextSessionIsBooster
                        ? 'Start booster session'
                        : 'Start training session',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                ProgressScreen(repository: repository),
                          ),
                        ),
                        icon: const Icon(Icons.show_chart),
                        label: const Text('Progress'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                ProgramScreen(repository: repository),
                          ),
                        ),
                        icon: const Icon(Icons.calendar_month),
                        label: const Text('Program'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const _HowToCard(),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _startSession(
    BuildContext context,
    int level, {
    required bool isBooster,
  }) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GameScreen(
          repository: repository,
          level: Level.forIndex(level),
          isBooster: isBooster,
        ),
      ),
    );
  }
}

class _ProgramCard extends StatelessWidget {
  const _ProgramCard({required this.status});

  final ProgramStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final highlight = status.phase == ProgramPhase.boosterDue;
    return Card(
      color: highlight
          ? scheme.tertiaryContainer
          : scheme.primaryContainer.withValues(alpha: 0.5),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  highlight ? Icons.notifications_active : Icons.flag,
                  color: scheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    status.headline,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              status.guidance,
              style: TextStyle(color: scheme.onSurfaceVariant, height: 1.35),
            ),
          ],
        ),
      ),
    );
  }
}

class _HowToCard extends StatelessWidget {
  const _HowToCard();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('How to play', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              'A scene flashes for a fraction of a second. Fixate on the centre. '
              'Two things happen at once:\n\n'
              '1. A vehicle appears in the middle — remember which one.\n'
              '2. A Route 66 sign appears out to the side — remember where.\n\n'
              'Then answer both. Get both right and the flash gets shorter; miss '
              'and it slows down. Your score is the shortest glimpse you can '
              'reliably read — lower is better.',
              style: TextStyle(color: scheme.onSurfaceVariant, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
