import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:finsight/modules/budget/budget_controller.dart';
import 'package:finsight/widgets/custom_text_field.dart';
import 'package:finsight/widgets/primary_button.dart';
import 'package:finsight/core/providers/settings_provider.dart';

class BudgetScreen extends ConsumerStatefulWidget {
  const BudgetScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends ConsumerState<BudgetScreen> {
  final _amountController = TextEditingController();

  Future<void> _updateBudget(bool isAdding) async {
    final amountText = _amountController.text.trim();
    if (amountText.isEmpty) return;

    final amount = double.tryParse(amountText);
    final isIndo = ref.read(settingsProvider).language == 'id';

    if (amount != null && amount > 0) {
      if (isAdding) {
        await ref.read(budgetProvider.notifier).addBudget(amount);
      } else {
        await ref.read(budgetProvider.notifier).removeBudget(amount);
      }

      final state = ref.read(budgetProvider);
      if (mounted) {
        if (state.error == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isIndo
                    ? (isAdding
                          ? "Anggaran Berhasil Ditambah"
                          : "Anggaran Berhasil Dikurangi")
                    : (isAdding
                          ? "Budget Added Successfully"
                          : "Budget Reduced Successfully"),
              ),
            ),
          );
          _amountController.clear();
          FocusScope.of(context).unfocus();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isIndo
                    ? "Gagal memperbarui anggaran: ${state.error}"
                    : "Failed to update budget: ${state.error}",
              ),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final budgetState = ref.watch(budgetProvider);
    final currentBudget = budgetState.currentBudget?.limitAmount;
    final isIndo = ref.watch(settingsProvider).language == 'id';
    final currencySymbol = ref.read(settingsProvider.notifier).currencySymbol;

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isIndo ? "Anggaran Bulanan" : "Monthly Budget",
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              width: double.infinity,
              decoration: BoxDecoration(
                color: colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Text(
                    isIndo ? "Limit Anggaran Saat Ini" : "Current Budget Limit",
                    style: GoogleFonts.inter(color: colorScheme.primary),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    currentBudget != null
                        ? "$currencySymbol${currentBudget.toStringAsFixed(ref.read(settingsProvider).currency == 'IDR' ? 0 : 2)}"
                        : (isIndo ? "Belum Diatur" : "Not Set"),
                    style: GoogleFonts.outfit(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            CustomTextField(
              label: isIndo ? "Nominal Perubahan" : "Change Nominal",
              hint: "e.g. 50000",
              keyboardType: TextInputType.number,
              controller: _amountController,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    text: isIndo ? "Kurangi" : "Reduce",
                    color: Colors.redAccent,
                    onPressed: () => _updateBudget(false),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: PrimaryButton(
                    text: isIndo ? "Tambah" : "Add",
                    onPressed: () => _updateBudget(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
