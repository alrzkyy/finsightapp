import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:finsight/core/providers/auth_provider.dart';
import 'package:finsight/widgets/custom_text_field.dart';
import 'package:finsight/widgets/primary_button.dart';
import 'package:finsight/main.dart';
import 'package:finsight/modules/auth/register_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  final bool showRegisterOnInit;
  const LoginScreen({super.key, this.showRegisterOnInit = false});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.showRegisterOnInit) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const RegisterScreen()),
        );
      });
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Email and password are required")),
      );
      return;
    }

    final success = await ref
        .read(authProvider.notifier)
        .signIn(email: email, password: password);

    if (success && mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const MainWrapper()),
        (route) => false,
      );
    } else if (!success && mounted) {
      final error = ref.read(authProvider).error;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error ?? "Login failed")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Logo/Icon
              Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.account_balance_wallet,
                      size: 50,
                      color: colorScheme.primary,
                    ),
                  )
                  .animate(
                    onPlay: (controller) => controller.repeat(reverse: true),
                  )
                  .moveY(
                    begin: -5,
                    end: 5,
                    duration: 2.seconds,
                    curve: Curves.easeInOut,
                  )
                  .animate()
                  .scale(duration: 600.ms)
                  .fadeIn(),
              const SizedBox(height: 24),
              Text(
                "Welcome Back",
                style: GoogleFonts.outfit(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ).animate().slideY(begin: 0.3, duration: 600.ms).fadeIn(),
              const SizedBox(height: 8),
              Text(
                "Sign in to continue your financial journey",
                style: GoogleFonts.inter(color: theme.hintColor, fontSize: 14),
                textAlign: TextAlign.center,
              ).animate().fadeIn(delay: 300.ms),
              const SizedBox(height: 48),

              // Form
              CustomTextField(
                label: "Email",
                hint: "alrzkyy@gmail.com",
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                icon: Icons.email_outlined,
              ).animate().fadeIn(delay: 400.ms).slideX(begin: -0.2),
              const SizedBox(height: 16),
              CustomTextField(
                label: "Password",
                hint: "••••••••",
                controller: _passwordController,
                isPassword: true,
                icon: Icons.lock_outline,
              ).animate().fadeIn(delay: 500.ms).slideX(begin: -0.2),

              const SizedBox(height: 32),
              PrimaryButton(
                text: "Login",
                isLoading: authState.isLoading,
                onPressed: _login,
              ).animate().fadeIn(delay: 600.ms).scale(),

              const SizedBox(height: 16),
              TextButton(
                onPressed: () async {
                  final success = await ref
                      .read(authProvider.notifier)
                      .signInAsGuest();
                  if (success && mounted) {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MainWrapper(),
                      ),
                      (route) => false,
                    );
                  }
                },
                child: Text(
                  "Continue as Guest",
                  style: GoogleFonts.inter(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ).animate().fadeIn(delay: 650.ms),

              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Don't have an account? ",
                    style: GoogleFonts.inter(color: theme.hintColor),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RegisterScreen(),
                        ),
                      );
                    },
                    child: Text(
                      "Sign Up",
                      style: GoogleFonts.inter(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ).animate().fadeIn(delay: 700.ms),
            ],
          ),
        ),
      ),
    );
  }
}
