import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finsight/modules/transaction/transaction_controller.dart';
import 'package:finsight/core/providers/settings_provider.dart';
import 'package:finsight/modules/profile/profile_screen.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  Future<void> _exportCSV(WidgetRef ref, BuildContext context) async {
    // ... (logic remains same, but maybe localize snackbar later)
    final transactions = ref.read(transactionProvider).transactions;
    final isIndo = ref.read(settingsProvider).language == 'id';

    if (transactions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isIndo ? "Tidak ada data untuk diekspor" : "No data to export",
          ),
        ),
      );
      return;
    }
    // ...
    try {
      final directory = await getApplicationDocumentsDirectory();
      final path =
          "${directory.path}/finsight_export_${DateTime.now().millisecondsSinceEpoch}.csv";
      final file = File(path);
      String csvContent = "ID,Date,Title,Category,Amount,PaymentMethod,Note\n";
      for (var t in transactions) {
        csvContent +=
            "${t.id},${t.date.toIso8601String()},${t.title},${t.category},${t.amount},${t.paymentMethod},${t.note ?? ''}\n";
      }
      await file.writeAsString(csvContent);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isIndo ? "Berhasil diekspor ke $path" : "Exported to $path",
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isIndo ? "Ekspor gagal: $e" : "Export failed: $e"),
        ),
      );
    }
  }

  Future<void> _launchUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final isIndo = settings.language == 'id';

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isIndo ? "Pengaturan" : "Settings",
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          SettingsTile(
            icon: Icons.brightness_6,
            title: isIndo ? "Mode Tema" : "Theme Mode",
            subtitle: '',
            onTap: () {},
            trailing: DropdownButton<ThemeMode>(
              value: settings.themeMode,
              underline: const SizedBox(),
              items: [
                DropdownMenuItem(
                  value: ThemeMode.light,
                  child: Text(isIndo ? "Terang" : "Light"),
                ),
                DropdownMenuItem(
                  value: ThemeMode.dark,
                  child: Text(isIndo ? "Gelap" : "Dark"),
                ),
                DropdownMenuItem(
                  value: ThemeMode.system,
                  child: Text(isIndo ? "Sistem" : "System"),
                ),
              ],
              onChanged: (mode) {
                if (mode != null) {
                  notifier.setThemeMode(mode);
                }
              },
            ),
          ),
          const SizedBox(height: 16),

          // Language Setting
          SettingsTile(
            icon: Icons.language,
            title: isIndo ? "Bahasa" : "Language",
            subtitle: isIndo ? "Indonesia" : "English",
            onTap: () {
              notifier.setLanguage(isIndo ? 'en' : 'id');
            },
            trailing: Text(
              isIndo ? "Ubah ke EN" : "Switch to ID",
              style: GoogleFonts.inter(
                color: colorScheme.primary,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Currency Setting
          SettingsTile(
            icon: Icons.monetization_on,
            title: isIndo ? "Mata Uang" : "Currency",
            subtitle: settings.currency,
            onTap: () {
              notifier.setCurrency(settings.currency == 'IDR' ? 'USD' : 'IDR');
            },
            trailing: Text(
              settings.currency == 'IDR' ? "Hub ke USD" : "Switch to IDR",
              style: GoogleFonts.inter(
                color: colorScheme.primary,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 16),

          SettingsTile(
            icon: Icons.download,
            title: isIndo ? "Ekspor ke CSV" : "Export to CSV",
            subtitle: isIndo
                ? "Simpan riwayat transaksi secara lokal"
                : "Save your transaction history locally",
            onTap: () => _exportCSV(ref, context),
          ),
          const SizedBox(height: 16),

          SettingsTile(
            icon: Icons.cloud_upload,
            title: isIndo ? "Status Sinkronisasi" : "Sync Status",
            subtitle: isIndo
                ? "Cek koneksi dan sinkronisasi"
                : "Check connectivity and sync",
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isIndo
                        ? "Sinkronisasi otomatis saat online."
                        : "Sync happens automatically when online.",
                  ),
                ),
              );
            },
          ),
          SettingsTile(
            icon: Icons.person_outline,
            title: isIndo ? "Profil Saya" : "My Profile",
            subtitle: isIndo
                ? "Atur informasi pribadi"
                : "Manage personal information",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
          ),
          const SizedBox(height: 16),
          SettingsTile(
            icon: Icons.info,
            title: isIndo ? "Tentang" : "About",
            subtitle: "FinSight v1.0.0",
            onTap: () {},
          ),
          const SizedBox(height: 32),
          Text(
            isIndo ? "Hubungi Kami" : "Contact Us",
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          SettingsTile(
            icon: Icons.camera_alt_outlined,
            title: "Instagram",
            subtitle: "@alrzkyy11_",
            onTap: () => _launchUrl("https://instagram.com/alrzkyy11_"),
          ),
          const SizedBox(height: 12),
          SettingsTile(
            icon: Icons.telegram_outlined,
            title: "Telegram",
            subtitle: "@alkermann",
            onTap: () => _launchUrl("https://t.me/alkermann"),
          ),
          const SizedBox(height: 12),
          SettingsTile(
            icon: Icons.code,
            title: "GitHub",
            subtitle: "@alrzkyy",
            onTap: () => _launchUrl("https://github.com/alrzkyy"),
          ),
          const SizedBox(height: 12),
          SettingsTile(
            icon: Icons.message_outlined,
            title: "WhatsApp",
            subtitle: "+2347020887193",
            onTap: () => _launchUrl("https://wa.me/2347020887193?text=Permisi"),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  const SettingsTile({
    Key? key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: colorScheme.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: colorScheme.primary),
      ),
      title: Text(title, style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: GoogleFonts.inter(fontSize: 12)),
      trailing: trailing ?? const Icon(Icons.chevron_right),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      tileColor: theme.cardColor,
    );
  }
}
