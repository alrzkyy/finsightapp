import 'dart:developer';
import 'package:finsight/core/models/budget_model.dart';
import 'package:finsight/core/services/connectivity_service.dart';
import 'package:finsight/core/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
// import 'package:intl/intl.dart';

class BudgetRepository {
  final ConnectivityService _connectivity;

  SupabaseClient? get _supabase => SupabaseService.instance.client;

  BudgetRepository(this._connectivity);

  // Removed _currentMonthKey as schema uses separate columns now

  Future<void> _ensureOnline() async {
    final isOnline = await _connectivity.isOnline;
    if (!isOnline) {
      throw Exception(
        "No Internet Connection. Budget settings require internet.",
      );
    }
    if (_supabase == null) {
      throw Exception("Server Connection Failed.");
    }
  }

  Future<BudgetModel?> getBudget() async {
    await _ensureOnline();
    try {
      final now = DateTime.now();
      final month = now.month.toString().padLeft(2, '0');
      final year = now.year;

      final userId = _supabase!.auth.currentUser?.id;
      if (userId == null) throw Exception("User not authenticated");

      final data = await _supabase!
          .from('budgets')
          .select()
          .eq('user_id', userId)
          .eq('month', month)
          .eq('year', year)
          .maybeSingle();

      if (data != null) return BudgetModel.fromMap(data);
      return null;
    } catch (e) {
      log("Supabase Budget Fetch Error: $e");
      return null;
    }
  }

  Future<void> addBudget(double nominal) async {
    await _ensureOnline();
    try {
      final current = await getBudget();
      final newAmount = (current?.limitAmount ?? 0) + nominal;
      await setBudget(newAmount);
    } catch (e) {
      log("Supabase Budget Add Error: $e");
      rethrow;
    }
  }

  Future<void> removeBudget(double nominal) async {
    await _ensureOnline();
    try {
      final current = await getBudget();
      final newAmount = (current?.limitAmount ?? 0) - nominal;
      await setBudget(newAmount.isNegative ? 0 : newAmount);
    } catch (e) {
      log("Supabase Budget Remove Error: $e");
      rethrow;
    }
  }

  Future<void> setBudget(double amount) async {
    await _ensureOnline();
    try {
      final now = DateTime.now();
      final month = now.month.toString().padLeft(2, '0');
      final year = now.year;

      final userId = _supabase!.auth.currentUser?.id;
      if (userId == null) throw Exception("User not authenticated");

      final budget = BudgetModel(
        month: month,
        year: year,
        limitAmount: amount, // model's toMap will handle toInt()
        userId: userId,
      );

      final existing = await _supabase!
          .from('budgets')
          .select()
          .eq('user_id', userId)
          .eq('month', month)
          .eq('year', year)
          .maybeSingle();

      if (existing != null) {
        await _supabase!
            .from('budgets')
            .update({'limit_amount': amount.toInt()}) // explicit toInt()
            .eq('id', existing['id']);
      } else {
        await _supabase!.from('budgets').insert(budget.toMap());
      }
    } catch (e) {
      log("Supabase Budget Set Error: $e");
      rethrow;
    }
  }
}
