import 'package:finsight/core/database/database_helper.dart';
import 'package:finsight/core/models/budget_model.dart';
import 'package:finsight/core/models/transaction_model.dart';

// Conditional Import
import 'package:finsight/core/database/database_helper_mobile.dart'
    if (dart.library.html) 'package:finsight/core/database/database_helper_web.dart';

// This class acts as the Singleton Facade
class SqliteHelper implements DatabaseHelper {
  static final SqliteHelper instance = SqliteHelper._init();
  late final DatabaseHelper _delegate;

  SqliteHelper._init() {
    _delegate = getDatabaseHelper();
  }

  @override
  Future<void> init() async {
    await _delegate.init();
  }

  @override
  Future<int> insertTransaction(TransactionModel transaction) =>
      _delegate.insertTransaction(transaction);

  @override
  Future<List<TransactionModel>> getTransactions() =>
      _delegate.getTransactions();

  @override
  Future<int> updateTransaction(TransactionModel transaction) =>
      _delegate.updateTransaction(transaction);

  @override
  Future<int> deleteTransaction(int id) => _delegate.deleteTransaction(id);

  @override
  Future<List<TransactionModel>> getUnsyncedTransactions() =>
      _delegate.getUnsyncedTransactions();

  @override
  Future<void> markAsSynced(int id) => _delegate.markAsSynced(id);

  @override
  Future<int> setBudget(BudgetModel budget) => _delegate.setBudget(budget);

  @override
  Future<BudgetModel?> getBudgetByMonth(String month) =>
      _delegate.getBudgetByMonth(month);

  @override
  Future<void> clearAllData() => _delegate.clearAllData();
}
