import 'dart:developer';
import 'package:finsight/core/services/connectivity_service.dart';
import 'package:finsight/core/models/transaction_model.dart';
import 'package:finsight/core/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class MonthlyTrend {
  final String month;
  final double income;
  final double expense;

  MonthlyTrend({
    required this.month,
    required this.income,
    required this.expense,
  });
}

class AnalyticsData {
  final double totalExpense;
  final double totalIncome;
  final Map<String, double> categoryBreakdown;
  final List<MonthlyTrend> monthlyTrends;

  AnalyticsData({
    required this.totalExpense,
    required this.totalIncome,
    required this.categoryBreakdown,
    required this.monthlyTrends,
  });
}

class AnalyticsRepository {
  final ConnectivityService _connectivity;

  SupabaseClient? get _supabase => SupabaseService.instance.client;

  AnalyticsRepository(this._connectivity);

  Future<void> _ensureOnline() async {
    final isOnline = await _connectivity.isOnline;
    if (!isOnline) {
      throw Exception("No Internet Connection. Analytics require internet.");
    }
    if (_supabase == null) {
      throw Exception("Server Connection Failed.");
    }
  }

  Future<AnalyticsData> getAnalyticsData() async {
    await _ensureOnline();

    final userId = _supabase!.auth.currentUser?.id;
    if (userId == null)
      return AnalyticsData(
        totalExpense: 0,
        totalIncome: 0,
        categoryBreakdown: {},
        monthlyTrends: [],
      );

    try {
      final response = await _supabase!
          .from('transactions')
          .select()
          .eq('user_id', userId)
          .order('date', ascending: false);

      final List<dynamic> data = response;
      final transactions = data
          .map((json) => TransactionModel.fromMap(json))
          .toList();

      return _calculateAnalytics(transactions);
    } catch (e) {
      log("Supabase Analytics Fetch Error: $e");
      rethrow;
    }
  }

  AnalyticsData _calculateAnalytics(List<TransactionModel> transactions) {
    double currentMonthExpense = 0;
    double currentMonthIncome = 0;
    final Map<String, double> breakdown = {};

    final now = DateTime.now();

    // 1. Current Month Analytics
    final currentMonthTrx = transactions
        .where((t) => t.date.year == now.year && t.date.month == now.month)
        .toList();

    for (var t in currentMonthTrx) {
      if (t.type.toLowerCase() == 'expense') {
        currentMonthExpense += t.amount;
        breakdown[t.category] = (breakdown[t.category] ?? 0) + t.amount;
      } else {
        currentMonthIncome += t.amount;
      }
    }

    // 2. Monthly Trends (Last 6 Months)
    final List<MonthlyTrend> trends = [];
    for (int i = 5; i >= 0; i--) {
      final targetDate = DateTime(now.year, now.month - i, 1);
      final monthName = DateFormat('MMM').format(targetDate);

      double monthIncome = 0;
      double monthExpense = 0;

      final monthTrx = transactions
          .where(
            (t) =>
                t.date.year == targetDate.year &&
                t.date.month == targetDate.month,
          )
          .toList();

      for (var t in monthTrx) {
        if (t.type.toLowerCase() == 'expense') {
          monthExpense += t.amount;
        } else {
          monthIncome += t.amount;
        }
      }

      trends.add(
        MonthlyTrend(
          month: monthName,
          income: monthIncome,
          expense: monthExpense,
        ),
      );
    }

    return AnalyticsData(
      totalExpense: currentMonthExpense,
      totalIncome: currentMonthIncome,
      categoryBreakdown: breakdown,
      monthlyTrends: trends,
    );
  }
}
