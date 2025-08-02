import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:convert';
import '../models/food_item.dart';
import '../models/meal_log.dart';

class LocalDbService {
  static final LocalDbService _instance = LocalDbService._internal();
  factory LocalDbService() => _instance;
  LocalDbService._internal();

  Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'diet_app.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE meal_logs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            date TEXT,
            foods TEXT,
            mealType TEXT
          )
        ''');
      },
    );
  }

  Future<void> addMealLog(MealLog log) async {
    final dbClient = await db;
    await dbClient.insert(
      'meal_logs',
      {
        'date': log.date.toIso8601String(),
        'foods': jsonEncode(log.foods.map((f) => f.toJson()).toList()),
        'mealType': log.mealType,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<MealLog>> getMealLogsForDate(DateTime date) async {
    final dbClient = await db;
    final dateStr = date.toIso8601String().substring(0, 10);
    final result = await dbClient.query(
      'meal_logs',
      where: 'date LIKE ?',
      whereArgs: ['$dateStr%'],
    );
    return result.map((row) {
      final foodsJson = row['foods'] as String?;
      List<FoodItem> foodsList = [];
      if (foodsJson != null && foodsJson.isNotEmpty) {
        final decoded = jsonDecode(foodsJson);
        if (decoded is List) {
          foodsList = decoded.map((f) => FoodItem.fromJson(f)).toList();
        }
      }
      return MealLog(
        date: DateTime.parse(row['date'] as String),
        foods: foodsList,
        mealType: row['mealType'] as String? ?? 'Other',
      );
    }).toList();
  }

  // _parseFoodJson is no longer needed with JSON serialization
}
