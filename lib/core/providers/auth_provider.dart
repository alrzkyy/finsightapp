import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:finsight/core/models/user_profile.dart';
import 'package:finsight/core/services/supabase_service.dart';
import 'package:finsight/core/database/database_provider.dart';

class AuthState {
  final User? user;
  final UserProfile? profile;
  final bool isLoading;
  final String? error;

  AuthState({this.user, this.profile, this.isLoading = false, this.error});

  AuthState copyWith({
    User? user,
    UserProfile? profile,
    bool? isLoading,
    String? error,
  }) {
    return AuthState(
      user: user ?? this.user,
      profile: profile ?? this.profile,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final SupabaseService _supabaseService;
  final Ref _ref;

  AuthNotifier(this._supabaseService, this._ref) : super(AuthState()) {
    _init();
  }

  void _init() {
    final user = _supabaseService.currentUser;
    if (user != null) {
      state = state.copyWith(user: user);
      _fetchProfile(user.id);
    }

    _supabaseService.client?.auth.onAuthStateChange.listen((data) {
      final AuthChangeEvent event = data.event;
      final Session? session = data.session;

      if (event == AuthChangeEvent.signedIn ||
          event == AuthChangeEvent.userUpdated) {
        if (session != null) {
          state = state.copyWith(user: session.user);
          _fetchProfile(session.user.id);
        }
      } else if (event == AuthChangeEvent.signedOut) {
        state = AuthState();
        _clearLocalData();
      }
    });
  }

  Future<void> _clearLocalData() async {
    try {
      await _ref.read(databaseProvider).clearAllData();
      print("Local Database Cleared for Next User");
    } catch (e) {
      print("Error Clearing Local DB: $e");
    }
  }

  Future<void> _fetchProfile(String userId) async {
    final profile = await _supabaseService.fetchProfile(userId);
    if (profile != null) {
      final userEmail = state.user?.email;
      if (profile.email.isEmpty && userEmail != null) {
        state = state.copyWith(profile: profile.copyWith(email: userEmail));
      } else {
        state = state.copyWith(profile: profile);
      }
    }
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _supabaseService.signUp(
        email: email,
        password: password,
        fullName: fullName,
      );
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> signIn({required String email, required String password}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _supabaseService.signIn(email: email, password: password);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<void> signOut() async {
    if (state.user?.isAnonymous ?? false) {
      print("Guest Logout Detected: Purging data before exit...");
      try {
        await _supabaseService.deleteUserData(state.user!.id);
      } catch (e) {
        print("Purge Error during sign-out: $e");
      }
    }
    await _supabaseService.signOut();
  }

  Future<bool> signInAsGuest() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _supabaseService.signInAnonymously();
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<void> updateProfileName(String newUsername) async {
    if (state.profile == null) return;
    state = state.copyWith(isLoading: true);
    final updatedProfile = state.profile!.copyWith(username: newUsername);
    try {
      await _supabaseService.updateProfile(updatedProfile);
      state = state.copyWith(profile: updatedProfile, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> updateAvatar(List<int> fileBytes) async {
    if (state.user == null) return;
    state = state.copyWith(isLoading: true);
    try {
      final avatarUrl = await _supabaseService.uploadAvatar(
        state.user!.id,
        fileBytes,
      );

      // MANDATORY: Update database with both avatar and current username
      final currentUsername =
          (state.profile?.username != null &&
              state.profile!.username.isNotEmpty)
          ? state.profile!.username
          : 'User_${state.user!.id.substring(0, 5)}';
      await _supabaseService.updateProfileData(
        state.user!.id,
        avatarUrl,
        currentUsername,
      );

      // Clean URL for DB, but add timestamp for UI state to force refresh
      final reactiveUrl =
          '$avatarUrl?t=${DateTime.now().millisecondsSinceEpoch}';

      if (state.profile != null) {
        final updatedProfile = state.profile!.copyWith(
          avatarUrl: avatarUrl,
          username: currentUsername,
        );
        state = state.copyWith(
          profile: updatedProfile.copyWith(avatarUrl: reactiveUrl),
          isLoading: false,
        );
      } else {
        // Fallback if profile doesn't exist yet in state
        final newProfile = UserProfile(
          id: state.user!.id,
          email: state.user!.email ?? '',
          username: currentUsername,
          avatarUrl: avatarUrl,
        );
        state = state.copyWith(
          profile: newProfile.copyWith(avatarUrl: reactiveUrl),
          isLoading: false,
        );
      }
      print('Proses Update Profil Selesai: $avatarUrl');
    } catch (e) {
      print('Gagal Update Profil: $e');
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> refreshProfile() async {
    if (state.user != null) {
      await _fetchProfile(state.user!.id);
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(SupabaseService.instance, ref);
});
