import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:finsight/core/services/gemini_service.dart';
import 'package:finsight/modules/transaction/transaction_controller.dart';
import 'package:finsight/widgets/primary_button.dart';
import 'package:finsight/core/providers/settings_provider.dart';

// Provides the insight string
final aiInsightProvider = StateProvider<String?>((ref) => null);
final aiInsightLoadingProvider = StateProvider<bool>((ref) => false);

class AIInsightScreen extends ConsumerStatefulWidget {
  const AIInsightScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AIInsightScreen> createState() => _AIInsightScreenState();
}

class _AIInsightScreenState extends ConsumerState<AIInsightScreen> {
  int _secondsRemaining = 0;
  Timer? _cooldownTimer;

  @override
  void initState() {
    super.initState();
    _loadCooldown();
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadCooldown() async {
    final prefs = await SharedPreferences.getInstance();
    final lastUsedStr = prefs.getString('ai_last_used_time');
    if (lastUsedStr != null) {
      final lastUsed = DateTime.parse(lastUsedStr);
      final diff = DateTime.now().difference(lastUsed).inSeconds;
      if (diff < 60) {
        setState(() {
          _secondsRemaining = 60 - diff;
        });
        _startTimer();
      }
    }
  }

  void _startTimer() {
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() {
          _secondsRemaining--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> _saveCooldown() async {
    final now = DateTime.now();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('ai_last_used_time', now.toIso8601String());
    setState(() {
      _secondsRemaining = 60;
    });
    _startTimer();
  }

  Future<void> _generateInsight() async {
    final isIndo = ref.read(settingsProvider).language == 'id';

    if (_secondsRemaining > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isIndo
                ? 'Tunggu $_secondsRemaining detik lagi untuk menggunakan fitur AI'
                : 'Wait $_secondsRemaining seconds more to use AI features',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    ref.read(aiInsightLoadingProvider.notifier).state = true;
    final allTransactions = ref.read(transactionProvider).transactions;
    final language = ref.read(settingsProvider).language;

    try {
      final insight = await GeminiService.instance.generateInsight(
        allTransactions,
        language: language,
      );
      ref.read(aiInsightProvider.notifier).state = insight;
      await _saveCooldown();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      ref.read(aiInsightLoadingProvider.notifier).state = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final insight = ref.watch(aiInsightProvider);
    final isLoading = ref.watch(aiInsightLoadingProvider);
    final isIndo = ref.watch(settingsProvider).language == 'id';

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isIndo ? "FinSight AI" : "FinSight AI",
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Image.network(
              'https://cdn-icons-png.flaticon.com/512/4712/4712109.png',
              height: 120,
              errorBuilder: (_, __, ___) =>
                  Icon(Icons.smart_toy, size: 80, color: colorScheme.primary),
            ).animate().scale(duration: 600.ms).fadeIn(),
            const SizedBox(height: 24),
            Text(
              isIndo
                  ? "Asisten Keuangan Pribadi Anda"
                  : "Your Personal Financial Assistant",
              style: GoogleFonts.outfit(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ).animate().slideY(begin: 0.2, duration: 600.ms).fadeIn(),
            const SizedBox(height: 16),
            Text(
              isIndo
                  ? "FinSight AI menganalisis pola pengeluaran Anda untuk memberikan tips cerdas."
                  : "FinSight AI analyzes your spending patterns to give you smart tips.",
              style: GoogleFonts.inter(color: theme.hintColor, fontSize: 14),
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 300.ms),
            const SizedBox(height: 32),

            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: colorScheme.primary.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colorScheme.primary.withOpacity(0.1)),
              ),
              child: isLoading
                  ? Center(
                      child: const CircularProgressIndicator()
                          .animate(onPlay: (controller) => controller.repeat())
                          .shimmer(duration: 1200.ms),
                    )
                  : Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.auto_awesome, color: Colors.amber[700]),
                            const SizedBox(width: 8),
                            Text(
                              isIndo ? "FinSight AI" : "FinSight AI",
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          insight ??
                              (isIndo
                                  ? "Data belum cukup untuk menghasilkan wawasan."
                                  : "Not enough data to generate insights yet."),
                          style: GoogleFonts.inter(fontSize: 16, height: 1.5),
                          textAlign: TextAlign.justify,
                        ),
                      ],
                    ),
            ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.1),

            const SizedBox(height: 32),
            PrimaryButton(
              text: isLoading
                  ? (isIndo ? "Sedang Memproses..." : "Processing...")
                  : (_secondsRemaining > 0
                        ? (isIndo
                              ? "Tunggu ($_secondsRemaining s)"
                              : "Wait ($_secondsRemaining s)")
                        : (isIndo ? "Perbarui Analisis" : "Refresh Analysis")),
              onPressed: (isLoading || _secondsRemaining > 0)
                  ? null
                  : () => _generateInsight(),
            ),
          ],
        ),
      ),
    );
  }
}
