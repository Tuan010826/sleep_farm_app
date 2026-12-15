import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/sleep_provider.dart';
import '../services/sleep_calculator_service.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  Future<void> _pickWakeUpTime(BuildContext context, SleepProvider provider) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: provider.wakeUpTime,
    );
    if (picked != null) {
      provider.setWakeUpTime(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SleepProvider>();
    final formattedWakeTime = SleepCalculatorService.formatTime(provider.wakeUpTime);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
        children: [
          const Text(
            'Lịch ngủ thông minh',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          // Thẻ chọn giờ thức dậy
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1F2E),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
            ),
            child: Column(
              children: [
                const Text(
                  'Bạn muốn thức dậy lúc mấy giờ?',
                  style: TextStyle(color: Colors.white70, fontSize: 15),
                ),
                const SizedBox(height: 14),
                InkWell(
                  onTap: () => _pickWakeUpTime(context, provider),
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3949AB),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      formattedWakeTime,
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Chạm vào giờ để thay đổi',
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Khung giờ đi ngủ gợi ý (đã cộng ${provider.fallAsleepMinutes} phút vào giấc):',
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          ),
          const SizedBox(height: 12),
          // Danh sách 3 khung giờ chu kỳ
          ...List.generate(provider.options.length, (index) {
            final option = provider.options[index];
            final isSelected = provider.selectedOptionIndex == index;
            final bedTimeText = SleepCalculatorService.formatTime(option.bedtime);

            return GestureDetector(
              onTap: () => provider.selectOption(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF283149)
                      : const Color(0xFF1A1F2E),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF8C9EFF)
                        : Colors.white.withValues(alpha: 0.05),
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isSelected ? Icons.check_circle_rounded : Icons.nightlight_round,
                      color: isSelected ? const Color(0xFF8C9EFF) : Colors.white54,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Đi ngủ lúc $bedTimeText',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${option.cycles} chu kỳ • ${option.hours} tiếng ngủ',
                            style: const TextStyle(color: Colors.white60, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black26,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        option.label,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
          // Nút chốt lịch ngủ
          ElevatedButton.icon(
            onPressed: () {
              provider.confirmSchedule();
              final chosenBedtime = SleepCalculatorService.formatTime(
                provider.currentSelectedOption.bedtime,
              );
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  behavior: SnackBarBehavior.floating,
                  margin: const EdgeInsets.fromLTRB(20, 0, 20, 96),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  content: Text(
                    'Đã chốt lịch: Nhắc ngủ lúc $chosenBedtime - Dậy lúc $formattedWakeTime',
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFB3C5FF),
              foregroundColor: const Color(0xFF101522),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            ),
            icon: const Icon(Icons.alarm_rounded),
            label: Text(
              'Chốt lịch ngủ lúc ${SleepCalculatorService.formatTime(provider.currentSelectedOption.bedtime)}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}