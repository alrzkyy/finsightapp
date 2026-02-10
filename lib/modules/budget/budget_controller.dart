import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finsight/core/models/budget_model.dart';
import 'package:finsight/core/repositories/budget_repository.dart';
import 'package:finsight/core/services/connectivity_service.dart';

class BudgetState {
  final BudgetModel? currentBudget;
  final bool isLoading;
  final String? error;

  BudgetState({this.currentBudget, this.isLoading = false, this.error});

  BudgetState copyWith({
    BudgetModel? currentBudget,
    bool? isLoading,
    String? error,
  }) {
    return BudgetState(
      currentBudget: currentBudget ?? this.currentBudget,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class BudgetController extends StateNotifier<BudgetState> {
  final BudgetRepository _repository;

  BudgetController(this._repository) : super(BudgetState()) {
    loadCurrentMonthBudget();
  }

  Future<void> loadCurrentMonthBudget() async {
    state = state.copyWith(isLoading: true);
    try {
      final budget = await _repository.getBudget();
      state = state.copyWith(currentBudget: budget, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> addBudget(double amount) async {
    try {
      await _repository.addBudget(amount);
      await loadCurrentMonthBudget();
    } catch (e) {
      state = state.copyWith(error: "Failed to add budget: $e");
    }
  }

  Future<void> removeBudget(double amount) async {
    try {
      await _repository.removeBudget(amount);
      await loadCurrentMonthBudget();
    } catch (e) {
      state = state.copyWith(error: "Failed to remove budget: $e");
    }
  }
}

final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  final connectivity = ref.watch(connectivityServiceProvider);
  return BudgetRepository(connectivity);
});

final budgetProvider = StateNotifierProvider<BudgetController, BudgetState>((
  ref,
) {
  final repository = ref.watch(budgetRepositoryProvider);
  return BudgetController(repository);
});
