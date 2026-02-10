import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsState {
  final String language; // 'id' or 'en'
  final String currency; // 'IDR' or 'USD'
  final ThemeMode themeMode;

  SettingsState({
    this.language = 'id',
    this.currency = 'IDR',
    this.themeMode = ThemeMode.system,
  });

  SettingsState copyWith({
    String? language,
    String? currency,
    ThemeMode? themeMode,
  }) {
    return SettingsState(
      language: language ?? this.language,
      currency: currency ?? this.currency,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier() : super(SettingsState());

  void setLanguage(String lang) => state = state.copyWith(language: lang);
  void setCurrency(String curr) => state = state.copyWith(currency: curr);
  void setThemeMode(ThemeMode mode) => state = state.copyWith(themeMode: mode);

  String get currencySymbol => state.currency == 'IDR' ? 'Rp' : '\$';
  String get currencyLocale => state.currency == 'IDR' ? 'id_ID' : 'en_US';
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>(
  (ref) {
    return SettingsNotifier();
  },
);
