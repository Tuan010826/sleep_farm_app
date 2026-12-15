import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/plant_species.dart';
import '../providers/sleep_provider.dart';

class FarmScreen extends StatelessWidget {
  const FarmScreen({super.key});

  IconData _getPlantIcon(String plantId, int growth) {
    if (growth == 0) return Icons.spa_outlined;
    if (growth == 1) return Icons.eco_rounded;
    switch (plantId) {
      case 'sunflower':
        return Icons.wb_sunny_rounded;
      case 'lavender':
        return Icons.local_florist_rounded;
      case 'ancient_tree':
        return Icons.forest_rounded;
      default:
        return Icons.park_rounded;
    }
  }

  Color _getPlantColor(String plantId) {
    switch (plantId) {
      case 'sunflower':
        return Colors.amberAccent;
      case 'lavender':
        return Colors.purpleAccent;
      case 'ancient_tree':
        return Colors.tealAccent;
      default:
        return Colors.lightGreenAccent;
    }
  }

  String _getGrowthLabel(int growth) {
    switch (growth) {
      case 0:
        return 'Giai đoạn 0/3: Hạt giống mới gieo';
      case 1:
        return 'Giai đoạn 1/3: Nảy mầm xanh';
      case 2:
        return 'Giai đoạn 2/3: Cây đang lớn';
      default:
        return 'Giai đoạn 3/3: Trưởng thành — Sẵn sàng thu hoạch!';
    }
  }

  void _showToast(BuildContext context, String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 96),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Text(message),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SleepProvider>();

    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final activePlant = provider.activePlant;
    final plantColor = _getPlantColor(activePlant.id);
    final isMature = provider.currentGrowth >= SleepProvider.maxGrowthStage;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
        children: [
          // Thanh tài nguyên trên cùng: Điểm, Bình nước, Chuỗi
          Row(
            children: [
              _ResourceChip(
                icon: Icons.stars_rounded,
                color: Colors.amberAccent,
                label: '${provider.points} điểm',
              ),
              const SizedBox(width: 8),
              _ResourceChip(
                icon: Icons.water_drop_rounded,
                color: Colors.lightBlueAccent,
                label: '${provider.waterCount} nước',
              ),
              const Spacer(),
              _ResourceChip(
                icon: Icons.local_fire_department_rounded,
                color: Colors.deepOrangeAccent,
                label: '${provider.streakDays} đêm',
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Khu vực Chậu cây trung tâm
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1F2E),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: plantColor.withValues(alpha: 0.25)),
            ),
            child: Column(
              children: [
                Text(
                  activePlant.name,
                  style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  _getGrowthLabel(provider.currentGrowth),
                  style: TextStyle(color: plantColor, fontSize: 13),
                ),
                const SizedBox(height: 22),
                CircleAvatar(
                  radius: 54,
                  backgroundColor: plantColor.withValues(alpha: 0.14),
                  child: Icon(
                    _getPlantIcon(activePlant.id, provider.currentGrowth),
                    size: 62,
                    color: plantColor,
                  ),
                ),
                const SizedBox(height: 20),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: provider.currentGrowth / SleepProvider.maxGrowthStage,
                    minHeight: 10,
                    backgroundColor: Colors.white12,
                    valueColor: AlwaysStoppedAnimation<Color>(plantColor),
                  ),
                ),
                const SizedBox(height: 20),

                // Hàng nút hành động: Mua nước + Tưới cây / Thu hoạch
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final ok = await provider.buyWater();
                          if (!context.mounted) return;
                          _showToast(
                            context,
                            ok
                                ? 'Đã mua 1 bình nước (-${SleepProvider.waterCost} điểm)'
                                : 'Không đủ ${SleepProvider.waterCost} điểm để mua nước!',
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          side: BorderSide(
                            color: Colors.lightBlueAccent.withValues(alpha: 0.5),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: const Icon(
                          Icons.shopping_bag_outlined,
                          size: 18,
                          color: Colors.lightBlueAccent,
                        ),
                        label: const Text(
                          'Mua nước (40đ)',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: isMature
                          ? ElevatedButton.icon(
                              onPressed: () async {
                                final reward = await provider.harvestActivePlant();
                                if (!context.mounted) return;
                                _showToast(
                                  context,
                                  'Thu hoạch thành công! Nhận +$reward điểm thưởng',
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.amberAccent,
                                foregroundColor: const Color(0xFF101522),
                                padding: const EdgeInsets.symmetric(vertical: 13),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              icon: const Icon(Icons.agriculture_rounded, size: 18),
                              label: Text(
                                'Thu hoạch (+${activePlant.harvestReward}đ)',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            )
                          : ElevatedButton.icon(
                              onPressed: () async {
                                final ok = await provider.waterActivePlant();
                                if (!context.mounted) return;
                                _showToast(
                                  context,
                                  ok
                                      ? 'Đã tưới cây! Cây lớn thêm 1 giai đoạn'
                                      : 'Bạn đã hết bình nước, hãy dùng điểm để mua thêm!',
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFB3C5FF),
                                foregroundColor: const Color(0xFF101522),
                                padding: const EdgeInsets.symmetric(vertical: 13),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              icon: const Icon(Icons.water_drop_rounded, size: 18),
                              label: const Text(
                                'Tưới cây (1 nước)',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Nút mô phỏng ngủ đúng giờ (phục vụ kiểm thử trước khi có báo thức thật ở Giai đoạn 3)
          TextButton.icon(
            onPressed: () async {
              final earned = await provider.completeGoodSleepNight();
              if (!context.mounted) return;
              _showToast(
                context,
                'Hoàn thành đêm ngủ đúng giờ! Nhận +$earned điểm giấc ngủ',
              );
            },
            icon: const Icon(Icons.nightlight_round, size: 18, color: Colors.amberAccent),
            label: const Text(
              'Mô phỏng hoàn thành 1 đêm ngủ đúng giờ (+100 điểm)',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ),
          const SizedBox(height: 18),

          // Khu vực Nhà vườn & Cửa hàng mở khóa hạt giống (PVZ Zen Garden)
          const Text(
            'Nhà vườn & Cửa hàng hạt giống',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...provider.plants.map((plant) {
            return _PlantCollectionCard(
              plant: plant,
              color: _getPlantColor(plant.id),
              icon: _getPlantIcon(plant.id, 3),
              isCurrentlyPlanted: plant.id == activePlant.id,
              onUnlock: () async {
                final ok = await provider.unlockPlantSpecies(plant);
                if (!context.mounted) return;
                _showToast(
                  context,
                  ok
                      ? 'Đã mở khóa và gieo hạt ${plant.name}!'
                      : 'Cần ${plant.unlockCost} điểm để mở khóa giống cây này!',
                );
              },
              onSelect: () => provider.selectActivePlant(plant.id),
            );
          }),
        ],
      ),
    );
  }
}

class _ResourceChip extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;

  const _ResourceChip({
    required this.icon,
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F2E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _PlantCollectionCard extends StatelessWidget {
  final PlantSpecies plant;
  final Color color;
  final IconData icon;
  final bool isCurrentlyPlanted;
  final VoidCallback onUnlock;
  final VoidCallback onSelect;

  const _PlantCollectionCard({
    required this.plant,
    required this.color,
    required this.icon,
    required this.isCurrentlyPlanted,
    required this.onUnlock,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F2E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isCurrentlyPlanted
              ? color.withValues(alpha: 0.6)
              : Colors.white.withValues(alpha: 0.05),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: plant.isUnlocked
                ? color.withValues(alpha: 0.15)
                : Colors.white10,
            child: Icon(
              plant.isUnlocked ? icon : Icons.lock_outline_rounded,
              color: plant.isUnlocked ? color : Colors.white38,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plant.name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 3),
                Text(
                  plant.isUnlocked
                      ? 'Đã thu hoạch: ${plant.harvestedCount} cây • Thưởng: +${plant.harvestReward}đ'
                      : plant.description,
                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          if (!plant.isUnlocked)
            ElevatedButton(
              onPressed: onUnlock,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amberAccent,
                foregroundColor: const Color(0xFF101522),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                '${plant.unlockCost}đ',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
            )
          else if (isCurrentlyPlanted)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Đang trồng',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            )
          else
            OutlinedButton(
              onPressed: onSelect,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Trồng', style: TextStyle(fontSize: 12)),
            ),
        ],
      ),
    );
  }
}