import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:finsight/core/services/connectivity_service.dart';
import 'package:finsight/modules/transaction/transaction_controller.dart';
import 'package:finsight/modules/budget/budget_controller.dart';
import 'package:finsight/widgets/transaction_card.dart';
import 'package:finsight/modules/transaction/add_transaction_screen.dart';
import 'package:finsight/core/providers/settings_provider.dart';
import 'package:finsight/core/providers/auth_provider.dart';
import 'package:finsight/modules/profile/profile_screen.dart';
import 'package:finsight/modules/transaction/transaction_list_screen.dart';
import 'package:finsight/widgets/mini_calculator.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionState = ref.watch(transactionProvider);
    final budgetState = ref.watch(budgetProvider);
    final isOnline = ref.watch(isOnlineProvider).value ?? false;
    final settings = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);
    final authState = ref.watch(authProvider);
    final profile = authState.profile;

    final totalExpense = ref.read(transactionProvider.notifier).totalExpense;
    final budgetLimit = budgetState.currentBudget?.limitAmount ?? 0.0;
    final budgetProgress = budgetLimit > 0
        ? (totalExpense / budgetLimit).clamp(0.0, 1.0)
        : 0.0;

    final isIndo = settings.language == 'id';
    final currencyFormat = NumberFormat.currency(
      locale: settingsNotifier.currencyLocale,
      symbol: settingsNotifier.currencySymbol,
      decimalDigits: settings.currency == 'IDR' ? 0 : 2,
    );

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isIndo ? 'Selamat Datang,' : 'Welcome,',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: theme.hintColor,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              profile?.username ?? 'User',
              style: GoogleFonts.outfit(
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.1),
        actions: [
          IconButton(
            icon: Icon(Icons.calculate_outlined, color: theme.hintColor),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => const MiniCalculator(),
              );
            },
          ),
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: Icon(
              isOnline ? Icons.wifi : Icons.wifi_off,
              size: 20,
              color: isOnline ? Colors.green : Colors.grey,
            ),
          ),
          IconButton(
            icon: CircleAvatar(
              radius: 14,
              backgroundColor: colorScheme.primary.withOpacity(0.1),
              backgroundImage: profile?.avatarUrl != null
                  ? NetworkImage(profile!.avatarUrl!)
                  : null,
              child: profile?.avatarUrl == null
                  ? Icon(Icons.person, size: 18, color: colorScheme.primary)
                  : null,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.refresh(transactionProvider);
          ref.refresh(budgetProvider);
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Budget Card
              Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          colorScheme.primary,
                          colorScheme.primary.withOpacity(0.8),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: colorScheme.primary.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isIndo ? "Sisa Anggaran" : "Remaining Budget",
                          style: GoogleFonts.inter(
                            color: Colors.white70,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          currencyFormat.format(budgetLimit - totalExpense),
                          style: GoogleFonts.inter(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 24),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: budgetProgress,
                            backgroundColor: Colors.white.withOpacity(0.2),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              budgetProgress > 0.9
                                  ? Colors.redAccent
                                  : Colors.white,
                            ),
                            minHeight: 8,
                          ),
                        ),
                      ],
                    ),
                  )
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .shimmer(duration: 3.seconds, color: Colors.white10)
                  .animate()
                  .fadeIn(duration: 800.ms)
                  .scale(
                    begin: const Offset(0.95, 0.95),
                    end: const Offset(1.0, 1.0),
                    duration: 1200.ms,
                    curve: Curves.elasticOut,
                  )
                  .slideY(begin: 0.2, end: 0),

              const SizedBox(height: 32),

              // Recent Transactions Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isIndo ? "Transaksi Terakhir" : "Recent Transactions",
                    style: GoogleFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const TransactionListScreen(),
                        ),
                      );
                    },
                    child: Text(
                      isIndo ? "Lihat Semua" : "See All",
                      style: GoogleFonts.inter(color: colorScheme.primary),
                    ),
                  ),
                ],
              ).animate().fadeIn(delay: 400.ms),

              const SizedBox(height: 8),

              if (transactionState.isLoading)
                const Center(child: CircularProgressIndicator())
              else if (transactionState.error != null)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      "Error: ${transactionState.error}",
                      style: GoogleFonts.inter(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              else if (transactionState.transactions.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 40),
                    child: Column(
                      children: [
                        Icon(
                          Icons.receipt_long,
                          size: 48,
                          color: theme.hintColor.withOpacity(0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isIndo
                              ? "Belum ada transaksi"
                              : "No transactions yet",
                          style: GoogleFonts.inter(color: theme.hintColor),
                        ),
                      ],
                    ),
                  ).animate().scale(duration: 500.ms),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: ref
                      .read(transactionProvider.notifier)
                      .recentTransactions
                      .length,
                  itemBuilder: (context, index) {
                    final transaction = ref
                        .read(transactionProvider.notifier)
                        .recentTransactions[index];
                    return TransactionCard(
                          transaction: transaction,
                          onDelete: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: Text(
                                  isIndo
                                      ? "Hapus Transaksi?"
                                      : "Delete Transaction?",
                                ),
                                content: Text(
                                  isIndo
                                      ? "Apakah Anda yakin ingin menghapus transaksi ini?"
                                      : "Are you sure you want to delete this transaction?",
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: Text(isIndo ? "Batal" : "Cancel"),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    style: TextButton.styleFrom(
                                      foregroundColor: Colors.red,
                                    ),
                                    child: Text(isIndo ? "Hapus" : "Delete"),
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
                        )
                        .animate(delay: (400 + (index * 150)).ms)
                        .fadeIn(duration: 400.ms)
                        .slideY(begin: 0.3, end: 0, curve: Curves.easeOutQuad);
                  },
                ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddTransactionScreen(),
            ),
          );
        },
        backgroundColor: colorScheme.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
