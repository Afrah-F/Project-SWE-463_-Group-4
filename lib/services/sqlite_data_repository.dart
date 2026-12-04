import 'dart:convert';

import 'package:sqflite_common/sqlite_api.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import '../models/budget_category.dart';
import '../models/expense.dart';
import '../models/savings_goal.dart';
import 'data_repository.dart';

class SqliteDataRepository implements DataRepository {
  late final Future<Database> _database = _openDatabase();

  // ==========================
  // Database Initialization
  // ==========================

  Future<Database> _openDatabase() async {
    return databaseFactoryFfiWeb.openDatabase(
      'mizania.db',
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE categories (
              user_id TEXT NOT NULL,
              id TEXT NOT NULL,
              data TEXT NOT NULL,
              PRIMARY KEY (user_id, id)
            )
          ''');

          await db.execute('''
            CREATE TABLE expenses (
              user_id TEXT NOT NULL,
              id TEXT NOT NULL,
              data TEXT NOT NULL,
              PRIMARY KEY (user_id, id)
            )
          ''');

          await db.execute('''
            CREATE TABLE savings_goals (
              user_id TEXT PRIMARY KEY,
              data TEXT NOT NULL
            )
          ''');

          await db.execute('''
            CREATE TABLE category_state (
              user_id TEXT PRIMARY KEY
            )
          ''');
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await db.execute('''
              CREATE TABLE IF NOT EXISTS category_state (
                user_id TEXT PRIMARY KEY
              )
            ''');

            await db.execute('''
              INSERT OR IGNORE INTO category_state (user_id)
              SELECT DISTINCT user_id FROM categories
            ''');
          }
        },
      ),
    );
  }

  Future<void> initialize() async {
    await _database;
  }

  // ==========================
  // Categories
  // ==========================

  @override
  Future<List<BudgetCategory>?> loadCategories(String uid) async {
    final db = await _database;

    final rows = await db.query(
      'categories',
      where: 'user_id = ?',
      whereArgs: [uid],
    );

    if (rows.isEmpty) {
      final state = await db.query(
        'category_state',
        where: 'user_id = ?',
        whereArgs: [uid],
      );

      return state.isEmpty ? null : <BudgetCategory>[];
    }

    return rows.map((row) {
      return BudgetCategory.fromJson(
        Map<String, dynamic>.from(
          jsonDecode(row['data'] as String) as Map,
        ),
      );
    }).toList();
  }

  @override
  Future<void> saveCategories(
    String uid,
    List<BudgetCategory> categories,
  ) async {
    final db = await _database;

    await db.transaction((txn) async {
      await txn.insert(
        'category_state',
        {'user_id': uid},
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );

      await txn.delete(
        'categories',
        where: 'user_id = ?',
        whereArgs: [uid],
      );

      for (final category in categories) {
        await txn.insert('categories', {
          'user_id': uid,
          'id': category.id,
          'data': jsonEncode(category.toJson()),
        });
      }
    });
  }

  // ==========================
  // Expenses
  // ==========================

  @override
  Future<List<Expense>> loadExpenses(String uid) async {
    final db = await _database;

    final rows = await db.query(
      'expenses',
      where: 'user_id = ?',
      whereArgs: [uid],
    );

    return rows.map((row) {
      return Expense.fromJson(
        Map<String, dynamic>.from(
          jsonDecode(row['data'] as String) as Map,
        ),
      );
    }).toList();
  }

  @override
  Future<void> saveExpenses(
    String uid,
    List<Expense> expenses,
  ) async {
    final db = await _database;

    await db.transaction((txn) async {
      await txn.delete(
        'expenses',
        where: 'user_id = ?',
        whereArgs: [uid],
      );

      for (final expense in expenses) {
        await txn.insert('expenses', {
          'user_id': uid,
          'id': expense.id,
          'data': jsonEncode(expense.toJson()),
        });
      }
    });
  }

  // ==========================
  // Savings Goals
  // ==========================

  @override
  Future<SavingsGoal?> loadGoal(String uid) async {
    final db = await _database;

    final rows = await db.query(
      'savings_goals',
      where: 'user_id = ?',
      whereArgs: [uid],
      limit: 1,
    );

    if (rows.isEmpty) return null;

    return SavingsGoal.fromJson(
      Map<String, dynamic>.from(
        jsonDecode(rows.first['data'] as String) as Map,
      ),
    );
  }

  @override
  Future<void> saveGoal(
    String uid,
    SavingsGoal? goal,
  ) async {
    final db = await _database;

    if (goal == null) {
      await db.delete(
        'savings_goals',
        where: 'user_id = ?',
        whereArgs: [uid],
      );
    } else {
      await db.insert(
        'savings_goals',
        {
          'user_id': uid,
          'data': jsonEncode(goal.toJson()),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }
}
