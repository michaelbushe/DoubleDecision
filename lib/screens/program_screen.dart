import 'package:flutter/material.dart';

import '../models/program.dart';
import '../models/session.dart';
import '../storage/stats_repository.dart';

/// Explains the ACTIVE-style protocol and shows the user's place in it.
class ProgramScreen extends StatelessWidget {
  const ProgramScreen({super.key, required this.repository});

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
        return Scaffold(
          appBar: AppBar(title: const Text('Training program')),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          status.headline,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          status.guidance,
                          style: TextStyle(
                            height: 1.4,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                _Milestone(
                  title: 'Core training',
                  detail: '10 sessions, about two a week for five weeks.',
                  done: status.coreCompleted,
                  total: TrainingProgram.coreSessions,
                  active: status.phase == ProgramPhase.core,
                ),
                _Milestone(
                  title: 'Booster block 1',
                  detail: '4 sessions, about one year after starting.',
                  done: status.boosterBlocksDone >= 1
                      ? TrainingProgram.boosterSessions
                      : (status.phase == ProgramPhase.boosterDue &&
                                status.boosterBlocksDone == 0
                            ? _boosterProgress(sessions, 0)
                            : 0),
                  total: TrainingProgram.boosterSessions,
                  active:
                      status.phase == ProgramPhase.boosterDue &&
                      status.boosterBlocksDone == 0,
                ),
                _Milestone(
                  title: 'Booster block 2',
                  detail: '4 sessions, about three years after starting.',
                  done: status.boosterBlocksDone >= 2
                      ? TrainingProgram.boosterSessions
                      : (status.phase == ProgramPhase.boosterDue &&
                                status.boosterBlocksDone == 1
                            ? _boosterProgress(sessions, 1)
                            : 0),
                  total: TrainingProgram.boosterSessions,
                  active:
                      status.phase == ProgramPhase.boosterDue &&
                      status.boosterBlocksDone == 1,
                  isLast: true,
                ),
                const SizedBox(height: 20),
                Card(
                  color: Theme.of(
                    context,
                  ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                  child: const Padding(
                    padding: EdgeInsets.all(18),
                    child: Text(
                      'Why boosters matter\n\n'
                      'In the 20-year ACTIVE trial follow-up, the group that did '
                      'speed-of-processing training PLUS booster sessions was the '
                      'only one with a statistically significant, lasting drop in '
                      'dementia risk (about 25% lower). Speed training without '
                      'boosters did not show the effect. That is why this app '
                      'tracks and reminds you about booster blocks.',
                      style: TextStyle(height: 1.45),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  int _boosterProgress(List<TrainingSession> sessions, int blockIndex) {
    final boosterDone = sessions.where((s) => s.isBooster).length;
    final within = boosterDone - blockIndex * TrainingProgram.boosterSessions;
    return within.clamp(0, TrainingProgram.boosterSessions);
  }
}

class _Milestone extends StatelessWidget {
  const _Milestone({
    required this.title,
    required this.detail,
    required this.done,
    required this.total,
    required this.active,
    this.isLast = false,
  });

  final String title;
  final String detail;
  final int done;
  final int total;
  final bool active;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final complete = done >= total;
    final color = complete
        ? scheme.primary
        : active
        ? scheme.tertiary
        : scheme.outline;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: complete ? scheme.primary : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 2),
                ),
                child: complete
                    ? Icon(Icons.check, size: 18, color: scheme.onPrimary)
                    : null,
              ),
              if (!isLast)
                Expanded(
                  child: Container(width: 2, color: scheme.outlineVariant),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: active ? scheme.tertiary : null,
                          ),
                        ),
                      ),
                      Text(
                        '$done/$total',
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    detail,
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
