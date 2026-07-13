import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/trial.dart';

/// An eight-spoke selector used for the peripheral response: the player taps
/// the direction where they believe the Route 66 sign appeared.
///
/// Optionally highlights the [correct] answer and the player's [chosen] answer
/// for post-response feedback.
class RadialSelector extends StatelessWidget {
  const RadialSelector({
    super.key,
    required this.onSelected,
    this.correct,
    this.chosen,
    this.enabled = true,
  });

  final ValueChanged<SpokeDirection> onSelected;
  final SpokeDirection? correct;
  final SpokeDirection? chosen;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = math.min(constraints.maxWidth, constraints.maxHeight);
        final center = Offset(size / 2, size / 2);
        final radius = size * 0.38;
        final btn = size * 0.16;

        Color colorFor(SpokeDirection d) {
          if (correct != null && d == correct) return scheme.primary;
          if (chosen != null && d == chosen && d != correct) {
            return scheme.error;
          }
          return scheme.surfaceContainerHighest;
        }

        Color fgFor(SpokeDirection d) {
          if (correct != null && d == correct) return scheme.onPrimary;
          if (chosen != null && d == chosen && d != correct) {
            return scheme.onError;
          }
          return scheme.onSurfaceVariant;
        }

        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            children: [
              // Centre reference dot.
              Positioned(
                left: center.dx - 4,
                top: center.dy - 4,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: scheme.outline,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              for (final d in SpokeDirection.values)
                Positioned(
                  left: center.dx + radius * math.sin(d.angle) - btn / 2,
                  top: center.dy - radius * math.cos(d.angle) - btn / 2,
                  child: SizedBox(
                    width: btn,
                    height: btn,
                    child: Material(
                      color: colorFor(d),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: enabled ? () => onSelected(d) : null,
                        child: Center(
                          child: Transform.rotate(
                            angle: d.angle,
                            child: Icon(
                              Icons.arrow_upward,
                              size: btn * 0.5,
                              color: fgFor(d),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
