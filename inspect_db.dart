import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:io';

Future<void> main() async {
  await dotenv.load();

  final supabase = await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL'] ?? '',
    anonKey: dotenv.env['SUPABASE_KEY'] ?? '',
  );

  final client = supabase.client;

  final testValues = ['Food', 'food', 'expense', 'income', 'Expense', 'Income'];

  print('--- Testing Type Values ---');
  for (final val in testValues) {
    print('Testing type: "$val"');
    try {
      final res = await client.from('transactions').insert({
        'title': 'Test Transaction',
        'amount': 1.0,
        'type': val,
        'date': DateTime.now().toIso8601String(),
        'payment_method': 'Cash',
      }).select();
      print('SUCCESS with "$val": $res');
      // Clean up
      if (res.isNotEmpty) {
        await client.from('transactions').delete().eq('id', res.first['id']);
      }
      break; // Found it!
    } catch (e) {
      print('FAILED with "$val": $e');
    }
  }

  exit(0);
}
