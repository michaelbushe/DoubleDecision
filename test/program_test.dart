import 'package:double_decision/models/program.dart';
import 'package:double_decision/models/session.dart';
import 'package:flutter_test/flutter_test.dart';

const day = 24 * 60 * 60 * 1000;

TrainingSession session(int startedAtMs, {bool booster = false}) =>
    TrainingSession(
      startedAtMs: startedAtMs,
      level: 1,
      trials: 24,
      thresholdMs: 120,
      accuracy: 0.8,
      durationMs: 60 * 60 * 1000,
      isBooster: booster,
    );

void main() {
  const program = TrainingProgram();

  test('no sessions -> notStarted', () {
    final s = program.status(const [], 1000);
    expect(s.phase, ProgramPhase.notStarted);
    expect(s.nextSessionIsBooster, isFalse);
  });

  test('fewer than 10 core sessions -> core phase', () {
    final sessions = List.generate(3, (i) => session(i * day));
    final s = program.status(sessions, 3 * day);
    expect(s.phase, ProgramPhase.core);
    expect(s.coreCompleted, 3);
  });

  test('10 core sessions before year 1 -> maintenance', () {
    final sessions = List.generate(10, (i) => session(i * day));
    final now = 30 * day; // one month in
    final s = program.status(sessions, now);
    expect(s.phase, ProgramPhase.maintenance);
    expect(s.nextSessionIsBooster, isFalse);
  });

  test('after 1 year with no booster done -> boosterDue', () {
    final sessions = List.generate(10, (i) => session(i * day));
    final now = 366 * day;
    final s = program.status(sessions, now);
    expect(s.phase, ProgramPhase.boosterDue);
    expect(s.nextSessionIsBooster, isTrue);
  });

  test('first booster block completed before year 3 -> maintenance', () {
    final core = List.generate(10, (i) => session(i * day));
    final boosters = List.generate(
      4,
      (i) => session((366 + i) * day, booster: true),
    );
    final now = 370 * day;
    final s = program.status([...core, ...boosters], now);
    expect(s.phase, ProgramPhase.maintenance);
    expect(s.boosterBlocksDone, 1);
  });

  test('both booster blocks completed -> complete', () {
    final core = List.generate(10, (i) => session(i * day));
    final b1 = List.generate(4, (i) => session((366 + i) * day, booster: true));
    final b2 = List.generate(
      4,
      (i) => session((3 * 365 + 1 + i) * day, booster: true),
    );
    final now = (3 * 365 + 10) * day;
    final s = program.status([...core, ...b1, ...b2], now);
    expect(s.phase, ProgramPhase.complete);
    expect(s.boosterBlocksDone, 2);
  });
}
