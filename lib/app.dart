import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/puzzles/presentation/screens/home_screen.dart';

class BrainRebusApp extends StatelessWidget {
  const BrainRebusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Brain Rebus',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const HomeScreen(),
    );
  }
}
