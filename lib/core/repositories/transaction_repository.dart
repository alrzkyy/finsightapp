import 'dart:developer';
import 'package:finsight/core/models/transaction_model.dart';
import 'package:finsight/core/services/connectivity_service.dart';
import 'package:finsight/core/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TransactionRepository {
  final ConnectivityService _connectivity;

  SupabaseClient? get _supabase => SupabaseService.instance.client;

  TransactionRepository(this._connectivity);

  Future<void> _ensureOnline() async {
    final isOnline = await _connectivity.isOnline;
    if (!isOnline) {
      throw Exception(
        "No Internet Connection. This app requires an internet connection.",
      );
    }
    if (_supabase == null) {
      throw Exception("Server Connection Failed. Please check your API Keys.");
    }
  }

  Future<List<TransactionModel>> getTransactions() async {
    await _ensureOnline();

    try {
      final userId = _supabase!.auth.currentUser?.id;
      if (userId == null) throw Exception("User not authenticated");

      final response = await _supabase!
          .from('transactions')
          .select()
          .eq('user_id', userId)
          .order('date', ascending: false);

      final List<dynamic> data = response;
      return data.map((json) => TransactionModel.fromMap(json)).toList();
    } catch (e) {
      log("Supabase Fetch Error: $e");
      rethrow;
    }
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    await _ensureOnline();

    try {
      final data = transaction.toMap();
      data.remove('id');
      data.remove('is_synced');

      // Ensure user_id is set
      if (data['user_id'] == null) {
        data['user_id'] = _supabase!.auth.currentUser?.id;
      }

      await _supabase!.from('transactions').insert(data);
    } catch (e) {
      log("Supabase Add Error: $e");
      rethrow;
    }
  }

  Future<void> deleteTransaction(String id) async {
    await _ensureOnline();

    try {
      await _supabase!.from('transactions').delete().eq('id', id);
    } catch (e) {
      log("Supabase Delete Error: $e");
      rethrow;
    }
  }
}
