import 'package:flutter/material.dart';

import '../storage/stats_repository.dart';
import '../widgets/stat_tile.dart';
import '../widgets/threshold_chart.dart';

/// Shows the user's training history and threshold trend over time.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.repository});

  final StatsRepository repository;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: repository,
      builder: (context, _) {
        final sessions = repository.sessions();
        final best = repository.bestThresholdMs();
        final totalMinutes =
            sessions.fold<int>(0, (s, e) => s + e.durationMs) ~/ 60000;
        return Scaffold(
          appBar: AppBar(title: const Text('Progress')),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: StatTile(
                        label: 'Sessions',
                        value: sessions.length.toString(),
                        icon: Icons.event_available,
                      ),
                    ),
                    const SizedBox(width: 12),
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
                        label: 'Time trained',
                        value: totalMinutes.toString(),
                        unit: 'min',
                        icon: Icons.timer_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Threshold over time',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Lower is better — a shorter glimpse you can still read.',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 220,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: ThresholdChart(sessions: sessions),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                if (sessions.isNotEmpty) ...[
                  Text(
                    'Recent sessions',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  ...sessions.reversed.take(20).map((s) {
                    final d = DateTime.fromMillisecondsSinceEpoch(
                      s.startedAtMs,
                    );
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(child: Text('${s.level}')),
                        title: Text(
                          '${s.thresholdMs.round()} ms  ·  '
                          '${(s.accuracy * 100).round()}% accuracy',
                        ),
                        subtitle: Text(
                          '${_date(d)}${s.isBooster ? '  ·  booster' : ''}',
                        ),
                      ),
                    );
                  }),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  String _date(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }
}
