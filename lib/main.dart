import 'package:flutter/material.dart';

import 'app.dart';
import 'storage/stats_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = await StatsRepository.load();
  runApp(DoubleDecisionApp(repository: repository));
}
