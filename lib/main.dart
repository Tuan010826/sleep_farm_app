import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/sleep_provider.dart';
import 'screens/main_wrapper.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => SleepProvider(),
      child: const SleepFarmApp(),
    ),
  );
}

class SleepFarmApp extends StatelessWidget {
  const SleepFarmApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SleepFarm',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF111520),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8C9EFF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const MainWrapper(),
    );
  }
}