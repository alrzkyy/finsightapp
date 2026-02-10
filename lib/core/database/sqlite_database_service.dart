import 'package:flutter/foundation.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:sqflite/sqflite.dart';
import 'package:finsight/core/database/app_database.dart';
import 'package:finsight/core/models/budget_model.dart';
import 'package:finsight/core/models/transaction_model.dart';
import 'package:finsight/core/services/sqlite_helper.dart';

class SqliteDatabaseService implements AppDatabase {
  final SqliteHelper _sqlite = SqliteHelper.instance;
  bool _isInitialized = false;

  @override
  Future<void> init() async {
    try {
      if (kIsWeb) {
        // Initialize FFI for Web
        databaseFactory = databaseFactoryFfiWeb;
      }
      await _sqlite.init();
      _isInitialized = true;
    } catch (e) {
      debugPrint("SQLite Init Error (Web/Mobile): $e");
      // App continues without local DB
      _isInitialized = false;
    }
  }

  @override
  Future<void> addTransaction(TransactionModel transaction) async {
    if (!_isInitialized) return;
    await _sqlite.insertTransaction(transaction);
  }

  Future<int?> addTransactionReturningId(TransactionModel transaction) async {
    if (!_isInitialized) return null;
    return await _sqlite.insertTransaction(transaction);
  }

  @override
  Future<List<TransactionModel>> getTransactions() async {
    if (!_isInitialized) return [];
    return await _sqlite.getTransactions();
  }

  @override
  Future<void> deleteTransaction(int id) async {
    if (!_isInitialized) return;
    await _sqlite.deleteTransaction(id);
  }

  @override
  Future<void> setBudget(BudgetModel budget) async {
    if (!_isInitialized) return;
    await _sqlite.setBudget(budget);
  }

  @override
  Future<BudgetModel?> getBudgetByMonth(String month) async {
    if (!_isInitialized) return null;
    return await _sqlite.getBudgetByMonth(month);
  }

  Future<List<TransactionModel>> getUnsyncedTransactions() async {
    if (!_isInitialized) return [];
    return await _sqlite.getUnsyncedTransactions();
  }

  Future<void> markAsSynced(int id) async {
    if (!_isInitialized) return;
    await _sqlite.markAsSynced(id);
  }

  @override
  Future<void> clearAllData() async {
    if (!_isInitialized) return;
    await _sqlite.clearAllData();
  }
}
