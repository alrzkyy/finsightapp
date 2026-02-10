import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:finsight/main.dart';
import 'package:finsight/core/services/supabase_service.dart';
import 'package:finsight/modules/auth/login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToHome();
  }

  _navigateToHome() async {
    await Future.delayed(const Duration(milliseconds: 3500));
    if (!mounted) return;

    final user = SupabaseService.instance.currentUser;

    if (user != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainWrapper()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const LoginScreen(showRegisterOnInit: true),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
                  Icons.account_balance_wallet,
                  size: 120,
                  color: Theme.of(context).colorScheme.primary,
                )
                .animate()
                .scale(duration: 1000.ms, curve: Curves.easeOutBack)
                .fadeIn(),
            const SizedBox(height: 24),
            Text(
                  "FinSight",
                  style: GoogleFonts.outfit(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                    letterSpacing: 2,
                  ),
                )
                .animate()
                .slideY(begin: 0.5, end: 0, duration: 800.ms)
                .fadeIn(delay: 400.ms)
                .shimmer(duration: 1500.ms, delay: 1000.ms),
            const SizedBox(height: 12),
            Text(
                  "developed by alrzkyy",
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Theme.of(context).hintColor,
                    letterSpacing: 3,
                    fontWeight: FontWeight.w300,
                  ),
                )
                .animate()
                .fadeIn(delay: 1200.ms)
                .blur(
                  begin: const Offset(10, 0),
                  end: Offset.zero,
                  duration: 800.ms,
                ),
          ],
        ),
      ),
    );
  }
}
