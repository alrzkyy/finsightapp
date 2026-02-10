import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:finsight/modules/transaction/transaction_controller.dart';
import 'package:finsight/widgets/transaction_card.dart';

class TransactionListScreen extends ConsumerWidget {
  const TransactionListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionState = ref.watch(transactionProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "History",
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
      ),
      body: transactionState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : TransactionStateList(transactionState: transactionState),
    );
  }
}

class TransactionStateList extends ConsumerWidget {
  final TransactionState transactionState;
  const TransactionStateList({super.key, required this.transactionState});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (transactionState.transactions.isEmpty) {
      return Center(
        child: Text(
          "No transactions found",
          style: GoogleFonts.inter(color: Theme.of(context).hintColor),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: transactionState.transactions.length,
      itemBuilder: (context, index) {
        final transaction = transactionState.transactions[index];
        return Dismissible(
          key: Key(transaction.id ?? index.toString()),
          direction: DismissDirection.endToStart,
          background: Container(
            color: Colors.redAccent,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (_) {
            if (transaction.id != null) {
              ref
                  .read(transactionProvider.notifier)
                  .deleteTransaction(transaction.id!);
            }
          },
          child: TransactionCard(
            transaction: transaction,
            onDelete: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Hapus Transaksi?"),
                  content: const Text(
                    "Apakah Anda yakin ingin menghapus transaksi ini?",
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text("Batal"),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: TextButton.styleFrom(foregroundColor: Colors.red),
                      child: const Text("Hapus"),
                    ),
                  ],
                ),
              );

              if (confirm == true && transaction.id != null) {
                ref
                    .read(transactionProvider.notifier)
                    .deleteTransaction(transaction.id!);
              }
            },
          ),
        );
      },
    );
  }
}
