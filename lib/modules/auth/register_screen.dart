import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:finsight/main.dart';
import 'package:finsight/core/providers/auth_provider.dart';
import 'package:finsight/widgets/custom_text_field.dart';
import 'package:finsight/widgets/primary_button.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("All fields are required")));
      return;
    }

    final success = await ref
        .read(authProvider.notifier)
        .signUp(email: email, password: password, fullName: name);

    if (success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Account created successfully!")),
        );
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const MainWrapper()),
          (route) => false,
        );
      }
    } else if (mounted) {
      final error = ref.read(authProvider).error;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error ?? "Registration failed")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            Text(
              "Create Account",
              style: GoogleFonts.outfit(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ).animate().slideY(begin: 0.3, duration: 600.ms).fadeIn(),
            const SizedBox(height: 8),
            Text(
              "Join the world of smart financial tracking",
              style: GoogleFonts.inter(color: theme.hintColor, fontSize: 14),
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 300.ms),
            const SizedBox(height: 48),

            CustomTextField(
              label: "Full Name",
              hint: "alrzkyy",
              controller: _nameController,
              icon: Icons.person_outline,
            ).animate().fadeIn(delay: 400.ms).slideX(begin: -0.2),
            const SizedBox(height: 16),
            CustomTextField(
              label: "Email",
              hint: "alrzkyy@gmail.com",
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              icon: Icons.email_outlined,
            ).animate().fadeIn(delay: 500.ms).slideX(begin: -0.2),
            const SizedBox(height: 16),
            CustomTextField(
              label: "Password",
              hint: "••••••••",
              controller: _passwordController,
              isPassword: true,
              icon: Icons.lock_outline,
            ).animate().fadeIn(delay: 600.ms).slideX(begin: -0.2),

            const SizedBox(height: 32),
            PrimaryButton(
              text: "Sign Up",
              isLoading: authState.isLoading,
              onPressed: _register,
            ).animate().fadeIn(delay: 700.ms).scale(),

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
            ).animate().fadeIn(delay: 750.ms),

            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Already have an account? ",
                  style: GoogleFonts.inter(color: theme.hintColor),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Text(
                    "Login",
                    style: GoogleFonts.inter(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ).animate().fadeIn(delay: 800.ms),
          ],
        ),
      ),
    );
  }
}
