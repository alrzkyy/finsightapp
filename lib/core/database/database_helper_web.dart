import 'dart:async';
import 'package:sqflite/sqflite.dart';
// sqflite_common_ffi_web uses databaseFactoryFfiWeb
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:finsight/core/database/database_helper.dart';
import 'package:finsight/core/models/budget_model.dart';
import 'package:finsight/core/models/transaction_model.dart';

DatabaseHelper getDatabaseHelper() => DatabaseHelperWeb();

class DatabaseHelperWeb implements DatabaseHelper {
  Database? _database;

  @override
  Future<void> init() async {
    if (_database != null) return;

    // Web requires databaseFactoryFfiWeb
    var factory = databaseFactoryFfiWeb;
    _database = await factory.openDatabase(
      'finsight_web.db',
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      ),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        date TEXT NOT NULL,
        note TEXT,
        payment_method TEXT NOT NULL,
        image_path TEXT,
        is_synced INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        icon TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE budgets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        month TEXT NOT NULL,
        limit_amount REAL NOT NULL
      )
    ''');

    await _seedCategories(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      try {
        await db.query('transactions', columns: ['is_synced']);
      } catch (e) {
        await db.execute(
          'ALTER TABLE transactions ADD COLUMN is_synced INTEGER NOT NULL DEFAULT 0',
        );
      }
    }
  }

  Future<void> _seedCategories(Database db) async {
    final categories = [
      {'name': 'Food', 'icon': 'fastfood'},
      {'name': 'Transport', 'icon': 'directions_car'},
      {'name': 'Shopping', 'icon': 'shopping_bag'},
      {'name': 'Entertainment', 'icon': 'movie'},
      {'name': 'Bills', 'icon': 'receipt'},
      {'name': 'Health', 'icon': 'local_hospital'},
      {'name': 'Education', 'icon': 'school'},
      {'name': 'Other', 'icon': 'category'},
    ];
    for (var cat in categories) {
      await db.insert('categories', cat);
    }
  }

  @override
  Future<int> insertTransaction(TransactionModel transaction) async {
    await init();
    return await _database!.insert('transactions', {
      ...transaction.toMap(),
      'is_synced': 0,
    });
  }

  @override
  Future<List<TransactionModel>> getTransactions() async {
    await init();
    final result = await _database!.query('transactions', orderBy: 'date DESC');
    return result.map((json) => TransactionModel.fromMap(json)).toList();
  }

  @override
  Future<int> updateTransaction(TransactionModel transaction) async {
    await init();
    final map = transaction.toMap();
    map['is_synced'] = 0;
    return await _database!.update(
      'transactions',
      map,
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  @override
  Future<int> deleteTransaction(int id) async {
    await init();
    return await _database!.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<List<TransactionModel>> getUnsyncedTransactions() async {
    await init();
    final result = await _database!.query(
      'transactions',
      where: 'is_synced = ?',
      whereArgs: [0],
    );
    return result.map((json) => TransactionModel.fromMap(json)).toList();
  }

  @override
  Future<void> markAsSynced(int id) async {
    await init();
    await _database!.update(
      'transactions',
      {'is_synced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<int> setBudget(BudgetModel budget) async {
    await init();
    final result = await _database!.query(
      'budgets',
      where: 'month = ?',
      whereArgs: [budget.month],
    );
    if (result.isNotEmpty) {
      return await _database!.update(
        'budgets',
        budget.toMap(),
        where: 'month = ?',
        whereArgs: [budget.month],
      );
    } else {
      return await _database!.insert('budgets', budget.toMap());
    }
  }

  @override
  Future<BudgetModel?> getBudgetByMonth(String month) async {
    await init();
    final result = await _database!.query(
      'budgets',
      where: 'month = ?',
      whereArgs: [month],
    );
    if (result.isNotEmpty) return BudgetModel.fromMap(result.first);
    return null;
  }

  @override
  Future<void> clearAllData() async {
    await init();
    await _database!.delete('transactions');
    await _database!.delete('budgets');
    await _database!.delete('categories');
    await _seedCategories(_database!);
  }
}
