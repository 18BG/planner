import 'package:flutter/material.dart';

import 'app/theme/app_theme.dart';
import 'features/simulation/presentation/pages/simulation_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PlannerUvApp());
}

class PlannerUvApp extends StatelessWidget {
  const PlannerUvApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Planner UV',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const SimulationPage(),
    );
  }
}
