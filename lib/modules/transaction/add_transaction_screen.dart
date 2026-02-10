import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:finsight/core/models/transaction_model.dart';
import 'package:finsight/core/services/gemini_service.dart';
import 'package:finsight/modules/transaction/transaction_controller.dart';
import 'package:finsight/widgets/custom_text_field.dart';
import 'package:finsight/widgets/primary_button.dart';
import 'package:finsight/core/providers/settings_provider.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final _dateController = TextEditingController();

  String _selectedCategory = 'Food';
  String _selectedPaymentMethod = 'Cash';
  String _selectedType = 'expense';
  DateTime _selectedDate = DateTime.now();

  bool _isAnalyzing = false;
  XFile? _receiptImage;
  Uint8List? _receiptImageBytes;

  final List<String> _categories = [
    'Food',
    'Transport',
    'Shopping',
    'Entertainment',
    'Bills',
    'Health',
    'Education',
    'Other',
  ];

  final List<String> _paymentMethods = ['Cash', 'Card', 'Transfer', 'E-Wallet'];
  final List<String> _types = ['income', 'expense'];

  @override
  void initState() {
    super.initState();
    _dateController.text = DateFormat('yyyy-MM-dd').format(_selectedDate);
  }

  Future<void> _pickImageAndAnalyze() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);

    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();

      setState(() {
        _receiptImage = pickedFile;
        _receiptImageBytes = bytes;
        _isAnalyzing = true;
      });

      final result = await GeminiService.instance.analyzeReceipt(pickedFile);
      final isIndo = ref.read(settingsProvider).language == 'id';

      if (result != null) {
        setState(() {
          if (result['amount'] != null) {
            _amountController.text = result['amount'].toString();
          }
          if (result['title'] != null) _titleController.text = result['title'];
          if (result['category'] != null &&
              _categories.contains(result['category'])) {
            _selectedCategory = result['category'];
          }
          if (result['date'] != null) {
            try {
              _selectedDate = DateTime.parse(result['date']);
              _dateController.text = DateFormat(
                'yyyy-MM-dd',
              ).format(_selectedDate);
            } catch (_) {}
          }
          if (result['type'] != null &&
              _types.contains(result['type'].toString().toLowerCase())) {
            _selectedType = result['type'].toString().toLowerCase();
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isIndo
                  ? 'Berhasil menganalisis struk! Verifikasi detailnya.'
                  : 'Receipt analyzed successfully! Verify details.',
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isIndo
                  ? 'Gagal menganalisis struk. Masukkan secara manual.'
                  : 'Could not analyze receipt. Please enter manually.',
            ),
          ),
        );
      }

      setState(() {
        _isAnalyzing = false;
      });
    }
  }

  void _saveTransaction() {
    final isIndo = ref.read(settingsProvider).language == 'id';
    if (_titleController.text.isEmpty || _amountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isIndo
                ? 'Harap isi Judul dan Jumlah'
                : 'Please fill Title and Amount',
          ),
        ),
      );
      return;
    }

    final transaction = TransactionModel(
      title: _titleController.text,
      amount: double.tryParse(_amountController.text) ?? 0.0,
      category: _selectedCategory,
      type: _selectedType,
      date: _selectedDate,
      note: _noteController.text,
      paymentMethod: _selectedPaymentMethod,
      imageUrl: _receiptImage?.path,
    );

    ref.read(transactionProvider.notifier).addTransaction(transaction);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isIndo = ref.watch(settingsProvider).language == 'id';
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isIndo ? "Tambah Transaksi" : "Add Transaction",
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 24),
              child: OutlinedButton.icon(
                onPressed: _isAnalyzing ? null : _pickImageAndAnalyze,
                icon: _isAnalyzing
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.camera_alt_outlined),
                label: Text(
                  _isAnalyzing
                      ? (isIndo
                            ? "Menganalisis Struk..."
                            : "Analyzing Receipt...")
                      : (isIndo
                            ? "Scan Struk dengan AI"
                            : "Scan Receipt with AI"),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  side: BorderSide(color: colorScheme.primary),
                  foregroundColor: colorScheme.primary,
                ),
              ),
            ),

            if (_receiptImageBytes != null && !_isAnalyzing)
              Container(
                height: 100,
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  image: DecorationImage(
                    image: MemoryImage(_receiptImageBytes!),
                    fit: BoxFit.cover,
                  ),
                ),
              ),

            CustomTextField(
              label: isIndo ? "Judul" : "Title",
              hint: isIndo ? "misal: Starbucks, Taksi" : "e.g. Starbucks, Taxi",
              controller: _titleController,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: isIndo ? "Jumlah" : "Amount",
              hint: "0.00",
              keyboardType: TextInputType.number,
              controller: _amountController,
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              value: _selectedType,
              decoration: InputDecoration(
                labelText: isIndo ? "Tipe" : "Type",
                filled: true,
                fillColor: theme.cardColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              items: _types
                  .map(
                    (t) => DropdownMenuItem(
                      value: t,
                      child: Text(
                        t == 'income'
                            ? (isIndo ? "Pemasukan" : "Income")
                            : (isIndo ? "Pengeluaran" : "Expense"),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (val) => setState(() => _selectedType = val!),
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: InputDecoration(
                labelText: isIndo ? "Kategori" : "Category",
                filled: true,
                fillColor: theme.cardColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              items: _categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (val) => setState(() => _selectedCategory = val!),
            ),
            const SizedBox(height: 16),

            CustomTextField(
              label: isIndo ? "Tanggal" : "Date",
              controller: _dateController,
              readOnly: true,
              icon: Icons.calendar_today,
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                );
                if (date != null) {
                  setState(() {
                    _selectedDate = date;
                    _dateController.text = DateFormat(
                      'yyyy-MM-dd',
                    ).format(date);
                  });
                }
              },
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              value: _selectedPaymentMethod,
              decoration: InputDecoration(
                labelText: isIndo ? "Metode Pembayaran" : "Payment Method",
                filled: true,
                fillColor: theme.cardColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              items: _paymentMethods
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (val) => setState(() => _selectedPaymentMethod = val!),
            ),
            const SizedBox(height: 16),

            CustomTextField(
              label: isIndo ? "Catatan (Opsional)" : "Note (Optional)",
              controller: _noteController,
            ),
            const SizedBox(height: 32),

            PrimaryButton(
              text: isIndo ? "Simpan Transaksi" : "Save Transaction",
              onPressed: _saveTransaction,
            ),
          ],
        ),
      ),
    );
  }
}
