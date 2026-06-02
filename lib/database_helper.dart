import 'package:flutter/foundation.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:path/path.dart';
import 'player_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    try {
      _database = await _initDatabase().timeout(const Duration(seconds: 5));
      return _database!;
    } catch (e) {
      debugPrint('Database Emergency Fallback: $e');
      // Return a temporary in-memory database if anything goes wrong
      _database = await openDatabase(inMemoryDatabasePath, version: 1, onCreate: _onCreate);
      return _database!;
    }
  }

  Future<Database> _initDatabase() async {
    try {
      if (kIsWeb) {
        databaseFactory = databaseFactoryFfiWeb;
      } else if (defaultTargetPlatform == TargetPlatform.windows || defaultTargetPlatform == TargetPlatform.linux) {
        try {
          sqfliteFfiInit();
          databaseFactory = databaseFactoryFfi;
        } catch (e) {
          debugPrint('FFI Init failed, falling back to memory: $e');
        }
      }
      
      String path;
      if (kIsWeb) {
        // Use in-memory for web to avoid SqfliteFfiWebException in some environments
        path = inMemoryDatabasePath;
      } else {
        try {
          path = join(await getDatabasesPath(), 'players_database.db');
        } catch (e) {
          path = inMemoryDatabasePath;
        }
      }

      return await openDatabase(
        path,
        version: 1,
        onCreate: _onCreate,
      );
    } catch (e) {
      debugPrint('Database initialization failed, using in-memory: $e');
      // Final fallback to in-memory
      return await openDatabase(
        inMemoryDatabasePath,
        version: 1,
        onCreate: _onCreate,
      );
    }
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE players (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        position TEXT,
        team TEXT
      )
    ''');
  }

  Future<int> insertPlayer(Player player) async {
    Database db = await database;
    return await db.insert('players', player.toMap());
  }

  Future<List<Player>> getPlayers() async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query('players');
    return List.generate(maps.length, (i) {
      return Player.fromMap(maps[i]);
    });
  }

  Future<int> updatePlayer(Player player) async {
    Database db = await database;
    return await db.update(
      'players',
      player.toMap(),
      where: 'id = ?',
      whereArgs: [player.id],
    );
  }

  Future<int> deletePlayer(int id) async {
    Database db = await database;
    return await db.delete(
      'players',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
