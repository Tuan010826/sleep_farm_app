import 'package:flutter/material.dart';
import '../models/plant_species.dart';
import '../models/sleep_log.dart';
import '../models/sleep_option.dart';
import '../services/database_service.dart';
import '../services/sleep_calculator_service.dart';

class SleepProvider extends ChangeNotifier {
  static const int waterCost = 40;
  static const int maxGrowthStage = 3;

  TimeOfDay _wakeUpTime = const TimeOfDay(hour: 6, minute: 30);
  int _fallAsleepMinutes = 15;
  int _selectedOptionIndex = 1;
  SleepOption? _scheduledOption;
  List<SleepOption> _options = [];

  // Dữ liệu đồng bộ từ SQLite
  bool _isLoading = true;
  int _points = 0;
  int _waterCount = 0;
  int _streakDays = 0;
  String _activePlantId = 'chestnut';
  int _currentGrowth = 0;
  List<PlantSpecies> _plants = [];
  List<SleepLog> _recentLogs = [];

  SleepProvider() {
    _recalculate();
    loadFromDatabase();
  }

  bool get isLoading => _isLoading;
  TimeOfDay get wakeUpTime => _wakeUpTime;
  int get fallAsleepMinutes => _fallAsleepMinutes;
  List<SleepOption> get options => _options;
  int get selectedOptionIndex => _selectedOptionIndex;
  SleepOption get currentSelectedOption => _options[_selectedOptionIndex];
  SleepOption? get scheduledOption => _scheduledOption;

  int get points => _points;
  int get waterCount => _waterCount;
  int get streakDays => _streakDays;
  String get activePlantId => _activePlantId;
  int get currentGrowth => _currentGrowth;
  List<PlantSpecies> get plants => _plants;
  List<SleepLog> get recentLogs => _recentLogs;

  PlantSpecies get activePlant {
    if (_plants.isEmpty) {
      return const PlantSpecies(
        id: 'chestnut',
        name: 'Hạt Dẻ Ngủ Ngon',
        description: '',
        unlockCost: 0,
        harvestReward: 60,
        isUnlocked: true,
        harvestedCount: 0,
      );
    }
    return _plants.firstWhere(
      (p) => p.id == _activePlantId,
      orElse: () => _plants.first,
    );
  }

  Future<void> loadFromDatabase() async {
    final db = DatabaseService.instance;
    final wallet = await db.getWallet();
    _points = wallet['points'] as int;
    _waterCount = wallet['water_count'] as int;
    _streakDays = wallet['streak_days'] as int;
    _activePlantId = wallet['active_plant_id'] as String;
    _currentGrowth = wallet['current_growth'] as int;

    _plants = await db.getAllPlants();
    _recentLogs = await db.getRecentSleepLogs();
    _isLoading = false;
    notifyListeners();
  }

  void _recalculate() {
    _options = SleepCalculatorService.calculateBedtimes(
      _wakeUpTime,
      fallAsleepMinutes: _fallAsleepMinutes,
    );
  }

  void setWakeUpTime(TimeOfDay newTime) {
    _wakeUpTime = newTime;
    _recalculate();
    notifyListeners();
  }

  void setFallAsleepMinutes(int minutes) {
    _fallAsleepMinutes = minutes;
    _recalculate();
    notifyListeners();
  }

  void selectOption(int index) {
    _selectedOptionIndex = index;
    notifyListeners();
  }

  void confirmSchedule() {
    _scheduledOption = _options[_selectedOptionIndex];
    notifyListeners();
  }

  // Hoàn thành 1 đêm ngủ đúng giờ: cộng điểm + lưu lịch sử SQLite
  Future<int> completeGoodSleepNight() async {
    _streakDays++;
    final int earned = 100 + (_streakDays > 1 ? 20 : 0);
    _points += earned;

    final now = DateTime.now();
    final dateStr =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}';
    final chosen = _scheduledOption ?? currentSelectedOption;

    final log = SleepLog(
      dateLabel: dateStr,
      bedtime: SleepCalculatorService.formatTime(chosen.bedtime),
      wakeupTime: SleepCalculatorService.formatTime(_wakeUpTime),
      cycles: chosen.cycles,
      pointsEarned: earned,
    );

    final db = DatabaseService.instance;
    await db.updateWallet(points: _points, streakDays: _streakDays);
    await db.insertSleepLog(log);
    _recentLogs = await db.getRecentSleepLogs();
    notifyListeners();
    return earned;
  }

  // Mua bình nước bằng điểm
  Future<bool> buyWater() async {
    if (_points < waterCost) return false;
    _points -= waterCost;
    _waterCount++;
    await DatabaseService.instance.updateWallet(
      points: _points,
      waterCount: _waterCount,
    );
    notifyListeners();
    return true;
  }

  // Tưới nước cho cây đang trồng
  Future<bool> waterActivePlant() async {
    if (_waterCount <= 0 || _currentGrowth >= maxGrowthStage) return false;
    _waterCount--;
    _currentGrowth++;
    await DatabaseService.instance.updateWallet(
      waterCount: _waterCount,
      currentGrowth: _currentGrowth,
    );
    notifyListeners();
    return true;
  }

  // Thu hoạch cây khi đạt cấp 3/3
  Future<int> harvestActivePlant() async {
    if (_currentGrowth < maxGrowthStage) return 0;
    final plant = activePlant;
    final int reward = plant.harvestReward;
    final int newHarvestCount = plant.harvestedCount + 1;

    _points += reward;
    _currentGrowth = 0;

    final db = DatabaseService.instance;
    await db.updateWallet(points: _points, currentGrowth: _currentGrowth);
    await db.incrementHarvestCount(plant.id, newHarvestCount);
    _plants = await db.getAllPlants();
    notifyListeners();
    return reward;
  }

  // Mở khóa giống cây mới trong nhà vườn
  Future<bool> unlockPlantSpecies(PlantSpecies plant) async {
    if (plant.isUnlocked || _points < plant.unlockCost) return false;
    _points -= plant.unlockCost;
    _activePlantId = plant.id;
    _currentGrowth = 0;

    final db = DatabaseService.instance;
    await db.unlockPlant(plant.id);
    await db.updateWallet(
      points: _points,
      activePlantId: _activePlantId,
      currentGrowth: _currentGrowth,
    );
    _plants = await db.getAllPlants();
    notifyListeners();
    return true;
  }

  // Đổi giống cây đang trồng trên chậu chính
  Future<void> selectActivePlant(String plantId) async {
    if (_activePlantId == plantId) return;
    _activePlantId = plantId;
    _currentGrowth = 0;
    await DatabaseService.instance.updateWallet(
      activePlantId: _activePlantId,
      currentGrowth: _currentGrowth,
    );
    notifyListeners();
  }
}