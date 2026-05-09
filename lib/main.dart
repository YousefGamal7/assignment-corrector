import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'ui/dashboard_screen.dart';

void main() {
  runApp(
    const ProviderScope(
      child: DartAssignmentGraderApp(),
    ),
  );
}

class DartAssignmentGraderApp extends StatelessWidget {
  const DartAssignmentGraderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dart Assignment Grader',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blueAccent,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        // Optional Fluent-like font adjustments
        fontFamily: 'Segoe UI', 
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blueAccent,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: 'Segoe UI',
      ),
      themeMode: ThemeMode.system, // Adapt to system theme
      home: const DashboardScreen(),
    );
  }
}
