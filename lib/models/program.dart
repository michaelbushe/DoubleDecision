import 'session.dart';

/// Where the user is within the training protocol.
enum ProgramPhase {
  /// No sessions completed yet.
  notStarted,

  /// Working through the initial block of core sessions.
  core,

  /// Core block finished; no booster is due yet.
  maintenance,

  /// A booster block is due (its window has opened and it isn't finished).
  boosterDue,

  /// All planned training, including both booster blocks, is complete.
  complete,
}

/// A snapshot of the user's progress through the training protocol, derived
/// purely from their completed [TrainingSession]s and the current time.
class ProgramStatus {
  const ProgramStatus({
    required this.phase,
    required this.coreCompleted,
    required this.boosterBlocksDone,
    required this.totalSessions,
    required this.headline,
    required this.guidance,
    required this.nextSessionIsBooster,
  });

  final ProgramPhase phase;
  final int coreCompleted;
  final int boosterBlocksDone;
  final int totalSessions;
  final String headline;
  final String guidance;

  /// Whether the next session the user starts should count as a booster.
  final bool nextSessionIsBooster;
}

/// Encodes the ACTIVE-trial speed-of-processing protocol.
///
/// The 2026 long-term results showed that the significant, lasting reduction in
/// dementia risk was seen specifically in the group that did the initial speed
/// training **plus booster sessions** — speed training *without* boosters did
/// not show the effect. This class turns that protocol into concrete, trackable
/// milestones:
///
///  * **Core block** — 10 sessions, about two per week over ~5 weeks.
///  * **Booster block 1** — 4 sessions, roughly one year after starting.
///  * **Booster block 2** — 4 sessions, roughly three years after starting.
///
/// The dates are real (a year is a year). The app surfaces the milestones and
/// reminds the user when a booster window opens, because the boosters are the
/// part of the protocol most strongly associated with the benefit.
class TrainingProgram {
  const TrainingProgram();

  static const int coreSessions = 10;
  static const int sessionsPerWeek = 2;
  static const int coreWeeks = 5;
  static const int boosterSessions = 4;

  static const int _msPerDay = 24 * 60 * 60 * 1000;

  /// Booster windows open this many days after the first session.
  static const List<int> boosterOffsetsDays = [365, 3 * 365];

  ProgramStatus status(List<TrainingSession> sessions, int nowMs) {
    if (sessions.isEmpty) {
      return const ProgramStatus(
        phase: ProgramPhase.notStarted,
        coreCompleted: 0,
        boosterBlocksDone: 0,
        totalSessions: 0,
        headline: 'Start your training',
        guidance:
            'The protocol is 10 core sessions, about two a week for five '
            'weeks. Begin whenever you are ready.',
        nextSessionIsBooster: false,
      );
    }

    final core = sessions.where((s) => !s.isBooster).length;
    final boosterDone = sessions.where((s) => s.isBooster).length;
    final startMs = sessions
        .map((s) => s.startedAtMs)
        .reduce((a, b) => a < b ? a : b);

    if (core < coreSessions) {
      final remaining = coreSessions - core;
      return ProgramStatus(
        phase: ProgramPhase.core,
        coreCompleted: core,
        boosterBlocksDone: 0,
        totalSessions: sessions.length,
        headline: 'Core training: $core of $coreSessions',
        guidance: remaining == 1
            ? 'One core session to go. Aim for two sessions a week.'
            : '$remaining core sessions to go. Aim for two sessions a week.',
        nextSessionIsBooster: false,
      );
    }

    // How many booster blocks have opened by now.
    var blocksOpen = 0;
    for (final offset in boosterOffsetsDays) {
      if (nowMs - startMs >= offset * _msPerDay) blocksOpen++;
    }

    // Booster sessions completed count toward the open blocks in order.
    final blocksCompleted = boosterDone ~/ boosterSessions;

    if (blocksOpen > blocksCompleted) {
      final done = boosterDone % boosterSessions;
      return ProgramStatus(
        phase: ProgramPhase.boosterDue,
        coreCompleted: core,
        boosterBlocksDone: blocksCompleted,
        totalSessions: sessions.length,
        headline: 'Booster due: $done of $boosterSessions',
        guidance:
            'A booster block is the part of the protocol most linked to the '
            'lasting benefit. Complete four booster sessions.',
        nextSessionIsBooster: true,
      );
    }

    if (blocksCompleted >= boosterOffsetsDays.length) {
      return ProgramStatus(
        phase: ProgramPhase.complete,
        coreCompleted: core,
        boosterBlocksDone: blocksCompleted,
        totalSessions: sessions.length,
        headline: 'Protocol complete',
        guidance:
            'You have finished the core block and all booster blocks. Keep '
            'training freely to maintain your gains.',
        nextSessionIsBooster: false,
      );
    }

    // Core done, next booster not yet due.
    final nextOffset = boosterOffsetsDays[blocksCompleted];
    final dueMs = startMs + nextOffset * _msPerDay;
    final daysUntil = ((dueMs - nowMs) / _msPerDay).ceil();
    return ProgramStatus(
      phase: ProgramPhase.maintenance,
      coreCompleted: core,
      boosterBlocksDone: blocksCompleted,
      totalSessions: sessions.length,
      headline: 'Core complete — maintaining',
      guidance: daysUntil > 0
          ? 'Your next booster block opens in about $daysUntil days. You can '
                'keep training freely until then.'
          : 'Your next booster block is available now.',
      nextSessionIsBooster: false,
    );
  }
}
