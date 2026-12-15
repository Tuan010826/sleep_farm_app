typedef DataMap = Map<String, dynamic>;

class PlantSpecies {
  final String id;
  final String name;
  final String description;
  final int unlockCost;
  final int harvestReward;
  final bool isUnlocked;
  final int harvestedCount;

  const PlantSpecies({
    required this.id,
    required this.name,
    required this.description,
    required this.unlockCost,
    required this.harvestReward,
    required this.isUnlocked,
    required this.harvestedCount,
  });

  factory PlantSpecies.fromMap(DataMap map) {
    return PlantSpecies(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String,
      unlockCost: map['unlock_cost'] as int,
      harvestReward: map['harvest_reward'] as int,
      isUnlocked: (map['is_unlocked'] as int) == 1,
      harvestedCount: map['harvested_count'] as int,
    );
  }
}