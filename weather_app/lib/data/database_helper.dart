import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/weather_location.dart';

class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'weather_app.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE locations (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            city TEXT NOT NULL,
            country TEXT NOT NULL,
            latitude REAL NOT NULL,
            longitude REAL NOT NULL,
            temperature REAL NOT NULL,
            feels_like REAL NOT NULL,
            description TEXT NOT NULL,
            icon_code TEXT NOT NULL,
            humidity INTEGER NOT NULL,
            wind_speed REAL NOT NULL,
            updated_at TEXT NOT NULL,
            UNIQUE(city, country)
          )
        ''');
      },
    );
  }

  Future<int> upsertLocation(WeatherLocation location) async {
    final db = await database;
    return db.insert(
      'locations',
      location.toDbMap()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<WeatherLocation>> getAllLocations() async {
    final db = await database;
    final rows = await db.query('locations', orderBy: 'city ASC');
    return rows.map(WeatherLocation.fromDbMap).toList();
  }

  Future<int> deleteLocation(int id) async {
    final db = await database;
    return db.delete('locations', where: 'id = ?', whereArgs: [id]);
  }

  Future<bool> cityAlreadySaved(String city, String country) async {
    final db = await database;
    final rows = await db.query(
      'locations',
      where: 'city = ? AND country = ?',
      whereArgs: [city, country],
    );
    return rows.isNotEmpty;
  }
}
