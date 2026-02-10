import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:finsight/core/providers/auth_provider.dart';
import 'package:finsight/modules/auth/login_screen.dart';
import 'package:finsight/widgets/custom_text_field.dart';
import 'package:finsight/widgets/primary_button.dart';
import 'package:image_picker/image_picker.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late TextEditingController _nameController;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(authProvider).profile;
    _nameController = TextEditingController(text: profile?.username ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _updateProfile() async {
    final newName = _nameController.text.trim();
    if (newName.isEmpty) return;

    await ref.read(authProvider.notifier).updateProfileName(newName);
    setState(() {
      _isEditing = false;
    });
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Profile updated")));
    }
  }

  Future<void> _updateProfileImage() async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();
      await ref.read(authProvider.notifier).updateAvatar(bytes);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Profile picture updated!")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Upload failed: $e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final profile = authState.profile;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // SYNC: Update controller if profile just finished loading and we aren't editing
    if (!_isEditing &&
        profile != null &&
        _nameController.text != profile.username) {
      Future.microtask(() {
        if (mounted && !_isEditing) {
          _nameController.text = profile.username;
        }
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Profile",
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Avatar
            Center(
              child: Stack(
                children: [
                  GestureDetector(
                    onTap: authState.isLoading ? null : _updateProfileImage,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withOpacity(0.1),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colorScheme.primary.withOpacity(0.2),
                          width: 2,
                        ),
                        image: profile?.avatarUrl != null
                            ? DecorationImage(
                                image: NetworkImage(profile!.avatarUrl!),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: authState.isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : profile?.avatarUrl == null
                          ? Icon(
                              Icons.person,
                              size: 60,
                              color: colorScheme.primary,
                            )
                          : null,
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: authState.isLoading ? null : _updateProfileImage,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Profile Info
            CustomTextField(
              label: "Username",
              controller: _nameController,
              readOnly: !_isEditing,
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: "Email",
              controller: TextEditingController(
                text: profile?.email ?? authState.user?.email ?? '',
              ),
              readOnly: true,
              icon: Icons.email_outlined,
            ),
            const SizedBox(height: 48),

            if (_isEditing)
              PrimaryButton(text: "Save Changes", onPressed: _updateProfile)
            else
              PrimaryButton(
                text: "Edit Profile",
                color: theme.cardColor,
                onPressed: () {
                  setState(() {
                    _isEditing = true;
                  });
                },
              ),

            const SizedBox(height: 16),
            PrimaryButton(
              text: "Logout",
              color: Colors.redAccent.withOpacity(0.1),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text("Logout"),
                    content: const Text("Are you sure you want to exit?"),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text("Cancel"),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text(
                          "Logout",
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                );

                if (confirm == true) {
                  await ref.read(authProvider.notifier).signOut();
                  if (mounted) {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (context) =>
                            const LoginScreen(showRegisterOnInit: true),
                      ),
                      (route) => false,
                    );
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
