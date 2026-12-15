import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/plant_species.dart' hide DataMap;
import '../models/sleep_log.dart' hide DataMap;

typedef DataMap = Map<String, dynamic>;

class DatabaseService {
  static final DatabaseService instance = DatabaseService._internal();
  DatabaseService._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final String dbPath = await getDatabasesPath();
    final String path = join(dbPath, 'sleep_farm.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE user_wallet (
            id INTEGER PRIMARY KEY,
            points INTEGER NOT NULL,
            water_count INTEGER NOT NULL,
            streak_days INTEGER NOT NULL,
            active_plant_id TEXT NOT NULL,
            current_growth INTEGER NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE plant_species (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            description TEXT NOT NULL,
            unlock_cost INTEGER NOT NULL,
            harvest_reward INTEGER NOT NULL,
            is_unlocked INTEGER NOT NULL,
            harvested_count INTEGER NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE sleep_logs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            date_label TEXT NOT NULL,
            bedtime TEXT NOT NULL,
            wakeup_time TEXT NOT NULL,
            cycles INTEGER NOT NULL,
            points_earned INTEGER NOT NULL
          )
        ''');

        await db.insert('user_wallet', {
          'id': 1,
          'points': 80,
          'water_count': 1,
          'streak_days': 0,
          'active_plant_id': 'chestnut',
          'current_growth': 0,
        });

        final List<DataMap> defaultPlants = [
          {
            'id': 'chestnut',
            'name': 'Hạt Dẻ Ngủ Ngon',
            'description': 'Giống cây cơ bản, dễ chăm sóc cho người mới bắt đầu.',
            'unlock_cost': 0,
            'harvest_reward': 60,
            'is_unlocked': 1,
            'harvested_count': 0,
          },
          {
            'id': 'sunflower',
            'name': 'Hướng Dương Bình Minh',
            'description': 'Tỏa nắng rực rỡ mỗi khi bạn thức dậy đúng chu kỳ.',
            'unlock_cost': 150,
            'harvest_reward': 110,
            'is_unlocked': 0,
            'harvested_count': 0,
          },
          {
            'id': 'lavender',
            'name': 'Oải Hương Thư Giãn',
            'description': 'Hương thơm dịu nhẹ giúp vào giấc sâu hơn.',
            'unlock_cost': 300,
            'harvest_reward': 200,
            'is_unlocked': 0,
            'harvested_count': 0,
          },
          {
            'id': 'ancient_tree',
            'name': 'Cổ Thụ Ánh Trăng',
            'description': 'Biểu tượng của kỷ luật giấc ngủ bền bỉ.',
            'unlock_cost': 500,
            'harvest_reward': 350,
            'is_unlocked': 0,
            'harvested_count': 0,
          },
        ];

        for (final plant in defaultPlants) {
          await db.insert('plant_species', plant);
        }
      },
    );
  }

  Future<DataMap> getWallet() async {
    final db = await database;
    final rows = await db.query('user_wallet', where: 'id = ?', whereArgs: [1]);
    return rows.first;
  }

  Future<void> updateWallet({
    int? points,
    int? waterCount,
    int? streakDays,
    String? activePlantId,
    int? currentGrowth,
  }) async {
    final db = await database;
    final DataMap updates = {};
    if (points != null) updates['points'] = points;
    if (waterCount != null) updates['water_count'] = waterCount;
    if (streakDays != null) updates['streak_days'] = streakDays;
    if (activePlantId != null) updates['active_plant_id'] = activePlantId;
    if (currentGrowth != null) updates['current_growth'] = currentGrowth;

    if (updates.isNotEmpty) {
      await db.update('user_wallet', updates, where: 'id = ?', whereArgs: [1]);
    }
  }

  Future<List<PlantSpecies>> getAllPlants() async {
    final db = await database;
    final rows = await db.query('plant_species');
    return rows.map((row) => PlantSpecies.fromMap(row)).toList();
  }

  Future<void> unlockPlant(String plantId) async {
    final db = await database;
    await db.update(
      'plant_species',
      {'is_unlocked': 1},
      where: 'id = ?',
      whereArgs: [plantId],
    );
  }

  Future<void> incrementHarvestCount(String plantId, int newCount) async {
    final db = await database;
    await db.update(
      'plant_species',
      {'harvested_count': newCount},
      where: 'id = ?',
      whereArgs: [plantId],
    );
  }

  Future<void> insertSleepLog(SleepLog log) async {
    final db = await database;
    await db.insert('sleep_logs', log.toMap());
  }

  Future<List<SleepLog>> getRecentSleepLogs({int limit = 7}) async {
    final db = await database;
    final rows = await db.query(
      'sleep_logs',
      orderBy: 'id DESC',
      limit: limit,
    );
    return rows.map((row) => SleepLog.fromMap(row)).toList();
  }
}