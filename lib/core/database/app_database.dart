import 'package:finsight/core/models/budget_model.dart';
import 'package:finsight/core/models/transaction_model.dart';

abstract class AppDatabase {
  Future<void> init();

  // Transactions
  Future<void> addTransaction(TransactionModel transaction);
  Future<List<TransactionModel>> getTransactions();
  Future<void> deleteTransaction(int id);
  // Future<void> updateTransaction(TransactionModel transaction); // Add if needed

  // Budgets
  Future<void> setBudget(BudgetModel budget);
  Future<BudgetModel?> getBudgetByMonth(String month);

  // General
  Future<void> clearAllData();
}
