import 'package:double_decision/app.dart';
import 'package:double_decision/storage/stats_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('home screen shows the start button and how-to', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final repo = await StatsRepository.load();

    await tester.pumpWidget(DoubleDecisionApp(repository: repo));
    await tester.pumpAndSettle();

    expect(find.text('Double Decision'), findsWidgets);
    expect(find.text('Start training session'), findsOneWidget);
    expect(find.text('How to play'), findsOneWidget);
    // No sessions yet -> program card prompts the user to start.
    expect(find.text('Start your training'), findsOneWidget);
  });
}
