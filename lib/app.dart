import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'storage/stats_repository.dart';
import 'theme.dart';

/// Root widget. Follows the device light/dark setting and hosts the home
/// screen. The [StatsRepository] is created once in `main` and passed down.
class DoubleDecisionApp extends StatelessWidget {
  const DoubleDecisionApp({super.key, required this.repository});

  final StatsRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Double Decision',
      debugShowCheckedModeBanner: false,
      theme: DoubleDecisionTheme.light(),
      darkTheme: DoubleDecisionTheme.dark(),
      themeMode: ThemeMode.system,
      home: HomeScreen(repository: repository),
    );
  }
}
