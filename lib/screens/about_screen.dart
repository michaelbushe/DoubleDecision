import 'package:flutter/material.dart';

/// Explains the science, the origin of the task, and the important caveats.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    TextStyle body = TextStyle(height: 1.5, color: scheme.onSurfaceVariant);
    return Scaffold(
      appBar: AppBar(title: const Text('About & the science')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('What this is', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Double Decision is a free, open-source reimplementation of a '
              'speed-of-processing (Useful Field of View) cognitive-training '
              'task. You fixate on the centre, a scene flashes briefly, and you '
              'report which vehicle you saw and where a Route 66 sign appeared. '
              'The exposure time adapts to your performance, so the task always '
              'sits at the edge of what you can do.',
              style: body,
            ),
            const SizedBox(height: 20),
            Text('The research', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'The task is modelled on the speed-of-processing training used in '
              'the ACTIVE trial (Advanced Cognitive Training for Independent '
              'and Vital Elderly), a randomised controlled trial of 2,832 '
              'adults aged 65+. A 20-year follow-up reported in 2026 found that '
              'participants who completed the speed training WITH booster '
              'sessions had roughly a 25% lower risk of being diagnosed with '
              'dementia, including Alzheimer’s disease. Speed training '
              'without boosters, and the memory and reasoning training arms, '
              'did not show a significant effect.',
              style: body,
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Primary reference',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    const SelectableText(
                      'ACTIVE trial 20-year follow-up. Alzheimer’s & '
                      'Dementia: Translational Research and Clinical '
                      'Interventions. DOI: 10.1002/trc2.70197',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Important caveats',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            _Bullet(
              'This app is NOT a medical device and does not diagnose, treat, '
              'or prevent any disease. It is an educational, open-source tool.',
              body,
            ),
            _Bullet(
              'It is an independent reimplementation. It is not affiliated with, '
              'endorsed by, or connected to Posit Science, BrainHQ, or the '
              'ACTIVE study investigators. "Double Decision" is used here as a '
              'descriptive name for the task.',
              body,
            ),
            _Bullet(
              'Using this specific app has not itself been tested in a trial. '
              'It reproduces the mechanics of the studied task; it cannot '
              'promise the same outcomes.',
              body,
            ),
            _Bullet(
              'Researchers quoted in the coverage urged caution: many outcomes '
              'were measured, and brain-training claims have been overstated '
              'before. Treat any benefit as plausible, not proven for you.',
              body,
            ),
            _Bullet(
              'If you have concerns about memory or cognition, talk to a '
              'qualified health professional.',
              body,
            ),
            const SizedBox(height: 20),
            Text('Open source', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Double Decision is released under the Apache 2.0 licence. '
              'Contributions are welcome at '
              'github.com/michaelbushe/DoubleDecision.',
              style: body,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text, this.style);

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 7, right: 10),
            child: Icon(
              Icons.circle,
              size: 7,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          Expanded(child: Text(text, style: style)),
        ],
      ),
    );
  }
}
