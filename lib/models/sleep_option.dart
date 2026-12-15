import 'package:flutter/material.dart';

class SleepOption {
  final TimeOfDay bedtime;
  final int cycles;
  final double hours;
  final String label;

  const SleepOption({
    required this.bedtime,
    required this.cycles,
    required this.hours,
    required this.label,
  });
}