import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finsight/core/models/transaction_model.dart';
import 'package:finsight/core/repositories/transaction_repository.dart';
import 'package:finsight/core/services/connectivity_service.dart';

import 'package:finsight/core/utils/auto_categorizer.dart';

class TransactionState {
  final List<TransactionModel> transactions;
  final bool isLoading;
  final String? error;

  TransactionState({
    this.transactions = const [],
    this.isLoading = false,
    this.error,
  });

  TransactionState copyWith({
    List<TransactionModel>? transactions,
    bool? isLoading,
    String? error,
  }) {
    return TransactionState(
      transactions: transactions ?? this.transactions,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class TransactionController extends StateNotifier<TransactionState> {
  final TransactionRepository _repository;

  TransactionController(this._repository) : super(TransactionState()) {
    loadTransactions();
  }

  Future<void> loadTransactions() async {
    state = state.copyWith(isLoading: true);
    try {
      final transactions = await _repository.getTransactions();
      state = state.copyWith(transactions: transactions, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    try {
      String category = transaction.category;
      if (category == 'Other' || category.isEmpty) {
        category = AutoCategorizer.categorize(transaction.title);
      }

      final newTransaction = transaction.copyWith(category: category);

      await _repository.addTransaction(newTransaction);

      // Reload to reflect changes (Supabase might have added ID, etc.)
      await loadTransactions();
    } catch (e) {
      String errorMessage = e.toString();
      if (errorMessage.contains('transactions_type_check')) {
        errorMessage = "Tipe transaksi tidak valid (harus income atau expense)";
      } else {
        errorMessage = "Failed to add: $e";
      }
      state = state.copyWith(error: errorMessage);
    }
  }

  Future<void> deleteTransaction(String id) async {
    try {
      await _repository.deleteTransaction(id);
      await loadTransactions();
    } catch (e) {
      state = state.copyWith(error: "Failed to delete: $e");
    }
  }

  double get totalExpense => state.transactions
      .where((t) => t.type.toLowerCase() == 'expense')
      .fold(0.0, (sum, t) => sum + t.amount);

  Map<String, double> get categoryBreakdown {
    final map = <String, double>{};
    for (var t in state.transactions) {
      map[t.category] = (map[t.category] ?? 0) + t.amount;
    }
    return map;
  }

  List<TransactionModel> get recentTransactions {
    // Sort by date desc if not already
    final sorted = List<TransactionModel>.from(state.transactions);
    sorted.sort((a, b) => b.date.compareTo(a.date));
    return sorted.take(5).toList();
  }
}

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  final connectivity = ref.watch(connectivityServiceProvider);
  return TransactionRepository(connectivity);
});

final transactionProvider =
    StateNotifierProvider<TransactionController, TransactionState>((ref) {
      final repository = ref.watch(transactionRepositoryProvider);
      return TransactionController(repository);
    });
