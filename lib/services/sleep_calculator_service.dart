import 'package:flutter/material.dart';
import '../models/sleep_option.dart';

class SleepCalculatorService {
  static const int cycleDurationMinutes = 90;

  static List<SleepOption> calculateBedtimes(
    TimeOfDay wakeUpTime, {
    int fallAsleepMinutes = 15,
  }) {
    final int wakeTotalMinutes = wakeUpTime.hour * 60 + wakeUpTime.minute;

    const List<_SleepPreset> presets = [
      _SleepPreset(cycles: 6, label: 'Ngủ sâu (9.0h)'),
      _SleepPreset(cycles: 5, label: 'Khuyên dùng (7.5h)'),
      _SleepPreset(cycles: 4, label: 'Tối thiểu (6.0h)'),
    ];

    return presets.map((preset) {
      final int sleepMinutes =
          preset.cycles * cycleDurationMinutes + fallAsleepMinutes;
      int bedTotalMinutes = (wakeTotalMinutes - sleepMinutes) % (24 * 60);
      if (bedTotalMinutes < 0) {
        bedTotalMinutes += 24 * 60;
      }

      return SleepOption(
        bedtime: TimeOfDay(
          hour: bedTotalMinutes ~/ 60,
          minute: bedTotalMinutes % 60,
        ),
        cycles: preset.cycles,
        hours: (preset.cycles * cycleDurationMinutes) / 60.0,
        label: preset.label,
      );
    }).toList();
  }

  static String formatTime(TimeOfDay time) {
    final String hour = time.hour.toString().padLeft(2, '0');
    final String minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

class _SleepPreset {
  final int cycles;
  final String label;

  const _SleepPreset({required this.cycles, required this.label});
}