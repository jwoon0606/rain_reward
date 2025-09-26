import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:math' as math;
import '../models/drain_record.dart';
import '../models/reward.dart';
import '../models/character_decoration.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'drain_records.db');
    return await openDatabase(
      path,
      version: 4,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE drain_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        imagePath TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        isCleaned INTEGER NOT NULL,
        rewardPoints INTEGER NOT NULL,
        userName TEXT DEFAULT '익명',
        likes INTEGER DEFAULT 0,
        isLiked INTEGER DEFAULT 0,
        location TEXT,
        riskLevel INTEGER DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE user_rewards (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type INTEGER NOT NULL,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        requiredPoints INTEGER NOT NULL,
        imageUrl TEXT,
        metadata TEXT,
        redeemedAt TEXT,
        isRedeemed INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE character_decorations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type INTEGER NOT NULL,
        description TEXT NOT NULL,
        properties TEXT NOT NULL,
        isEquipped INTEGER NOT NULL DEFAULT 0,
        acquiredAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE user_points (
        id INTEGER PRIMARY KEY,
        totalPoints INTEGER NOT NULL DEFAULT 0,
        spentPoints INTEGER NOT NULL DEFAULT 0,
        lastUpdated TEXT NOT NULL
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 4) {
      // Add riskLevel column if upgrading from version 3
      try {
        await db.execute('ALTER TABLE drain_records ADD COLUMN riskLevel INTEGER DEFAULT 1');
      } catch (e) {
        // If error, recreate table with new schema
        await db.execute('DROP TABLE IF EXISTS drain_records');
        await db.execute('''
          CREATE TABLE drain_records (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            latitude REAL NOT NULL,
            longitude REAL NOT NULL,
            imagePath TEXT NOT NULL,
            timestamp TEXT NOT NULL,
            isCleaned INTEGER NOT NULL,
            rewardPoints INTEGER NOT NULL,
            userName TEXT DEFAULT '익명',
            likes INTEGER DEFAULT 0,
            isLiked INTEGER DEFAULT 0,
            location TEXT,
            riskLevel INTEGER DEFAULT 1
          )
        ''');
      }
    }

    if (oldVersion < 3) {
      // 테이블 재생성 (SQLite는 ALTER TABLE이 제한적이므로)
      await db.execute('DROP TABLE IF EXISTS drain_records');
      await db.execute('''
        CREATE TABLE drain_records (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          latitude REAL NOT NULL,
          longitude REAL NOT NULL,
          imagePath TEXT NOT NULL,
          timestamp TEXT NOT NULL,
          isCleaned INTEGER NOT NULL,
          rewardPoints INTEGER NOT NULL,
          userName TEXT DEFAULT '익명',
          likes INTEGER DEFAULT 0,
          isLiked INTEGER DEFAULT 0,
          location TEXT,
          riskLevel INTEGER DEFAULT 1
        )
      ''');
    }

    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS user_rewards (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          type INTEGER NOT NULL,
          name TEXT NOT NULL,
          description TEXT NOT NULL,
          requiredPoints INTEGER NOT NULL,
          imageUrl TEXT,
          metadata TEXT,
          redeemedAt TEXT,
          isRedeemed INTEGER NOT NULL DEFAULT 0
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS character_decorations (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          type INTEGER NOT NULL,
          description TEXT NOT NULL,
          properties TEXT NOT NULL,
          isEquipped INTEGER NOT NULL DEFAULT 0,
          acquiredAt TEXT NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS user_points (
          id INTEGER PRIMARY KEY,
          totalPoints INTEGER NOT NULL DEFAULT 0,
          spentPoints INTEGER NOT NULL DEFAULT 0,
          lastUpdated TEXT NOT NULL
        )
      ''');
    }
  }

  Future<int> insertDrainRecord(DrainRecord record) async {
    final db = await database;
    return await db.insert('drain_records', record.toMap());
  }

  Future<List<DrainRecord>> getAllDrainRecords() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('drain_records');
    return List.generate(maps.length, (i) {
      return DrainRecord.fromMap(maps[i]);
    });
  }

  Future<List<DrainRecord>> getRecentRecordsNearLocation(
    double latitude,
    double longitude,
    double radiusKm,
    int daysSinceLimit,
  ) async {
    final db = await database;
    final DateTime cutoffDate = DateTime.now().subtract(Duration(days: daysSinceLimit));

    final List<Map<String, dynamic>> maps = await db.query(
      'drain_records',
      where: 'timestamp > ?',
      whereArgs: [cutoffDate.toIso8601String()],
    );

    List<DrainRecord> allRecords = List.generate(maps.length, (i) {
      return DrainRecord.fromMap(maps[i]);
    });

    // Filter by distance
    return allRecords.where((record) {
      double distance = _calculateDistance(
        latitude, longitude,
        record.latitude, record.longitude,
      );
      return distance <= radiusKm;
    }).toList();
  }

  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    // Haversine formula for distance calculation
    const double earthRadius = 6371; // km
    double dLat = _degreesToRadians(lat2 - lat1);
    double dLon = _degreesToRadians(lon2 - lon1);
    double a =
        _sin(dLat / 2) * _sin(dLat / 2) +
        _cos(_degreesToRadians(lat1)) * _cos(_degreesToRadians(lat2)) *
        _sin(dLon / 2) * _sin(dLon / 2);
    double c = 2 * _atan2(_sqrt(a), _sqrt(1 - a));
    return earthRadius * c;
  }

  double _degreesToRadians(double degrees) {
    return degrees * (3.14159265359 / 180);
  }

  double _sin(double x) => math.sin(x);
  double _cos(double x) => math.cos(x);
  double _sqrt(double x) => math.sqrt(x);
  double _atan2(double y, double x) => math.atan2(y, x);

  // Reward related methods
  Future<int> insertReward(Reward reward) async {
    final db = await database;
    return await db.insert('user_rewards', reward.toMap());
  }

  Future<List<Reward>> getAllRewards() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('user_rewards');
    return List.generate(maps.length, (i) {
      return Reward.fromMap(maps[i]);
    });
  }

  Future<int> updateReward(Reward reward) async {
    final db = await database;
    return await db.update(
      'user_rewards',
      reward.toMap(),
      where: 'id = ?',
      whereArgs: [reward.id],
    );
  }

  // Character decoration methods
  Future<int> insertDecoration(CharacterDecoration decoration) async {
    final db = await database;
    return await db.insert('character_decorations', decoration.toMap());
  }

  Future<List<CharacterDecoration>> getAllDecorations() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('character_decorations');
    return List.generate(maps.length, (i) {
      return CharacterDecoration.fromMap(maps[i]);
    });
  }

  Future<int> updateDecoration(CharacterDecoration decoration) async {
    final db = await database;
    return await db.update(
      'character_decorations',
      decoration.toMap(),
      where: 'id = ?',
      whereArgs: [decoration.id],
    );
  }

  // Points management
  Future<Map<String, int>> getUserPoints() async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query('user_points', limit: 1);

    if (result.isEmpty) {
      // Initialize points if not exists
      await db.insert('user_points', {
        'id': 1,
        'totalPoints': 0,
        'spentPoints': 0,
        'lastUpdated': DateTime.now().toIso8601String(),
      });
      return {'totalPoints': 0, 'spentPoints': 0, 'availablePoints': 0};
    }

    final points = result.first;
    final total = points['totalPoints'] as int;
    final spent = points['spentPoints'] as int;
    return {
      'totalPoints': total,
      'spentPoints': spent,
      'availablePoints': total - spent,
    };
  }

  Future<void> updateUserPoints(int totalPoints, int spentPoints) async {
    final db = await database;
    await db.update(
      'user_points',
      {
        'totalPoints': totalPoints,
        'spentPoints': spentPoints,
        'lastUpdated': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [1],
    );
  }
}