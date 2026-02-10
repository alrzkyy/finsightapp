import 'package:finsight/core/models/budget_model.dart';
import 'package:finsight/core/models/transaction_model.dart';

abstract class DatabaseHelper {
  Future<void> init();

  // Transactions
  Future<int> insertTransaction(TransactionModel transaction);
  Future<List<TransactionModel>> getTransactions();
  Future<int> updateTransaction(TransactionModel transaction);
  Future<int> deleteTransaction(int id);

  // Sync
  Future<List<TransactionModel>> getUnsyncedTransactions();
  Future<void> markAsSynced(int id);

  // Budgets
  Future<int> setBudget(BudgetModel budget);
  Future<BudgetModel?> getBudgetByMonth(String month);
  Future<void> clearAllData();
}
