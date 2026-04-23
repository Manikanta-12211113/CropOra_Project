import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsState {
  final bool pushNotifications;
  final bool emailNotifications;
  final ThemeMode themeMode;
  final Locale locale;

  const SettingsState({
    required this.pushNotifications,
    required this.emailNotifications,
    required this.themeMode,
    required this.locale,
  });

  SettingsState copyWith({
    bool? pushNotifications,
    bool? emailNotifications,
    ThemeMode? themeMode,
    Locale? locale,
  }) {
    return SettingsState(
      pushNotifications: pushNotifications ?? this.pushNotifications,
      emailNotifications: emailNotifications ?? this.emailNotifications,
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier()
      : super(const SettingsState(
          pushNotifications: true,
          emailNotifications: false,
          themeMode: ThemeMode.system, // Default
          locale: Locale('en'),
        )) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final push = prefs.getBool('pushNotifications') ?? true;
    final email = prefs.getBool('emailNotifications') ?? false;
    
    // 0: system, 1: light, 2: dark
    final themeIndex = prefs.getInt('themeMode') ?? 0;
    ThemeMode loadedTheme;
    if (themeIndex == 1) {
      loadedTheme = ThemeMode.light;
    } else if (themeIndex == 2) {
      loadedTheme = ThemeMode.dark;
    } else {
      loadedTheme = ThemeMode.system;
    }

    final localeStr = prefs.getString('languageCode') ?? 'en';

    state = SettingsState(
      pushNotifications: push,
      emailNotifications: email,
      themeMode: loadedTheme,
      locale: Locale(localeStr),
    );
  }

  Future<void> setPushNotifications(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('pushNotifications', value);
    state = state.copyWith(pushNotifications: value);
  }

  Future<void> setEmailNotifications(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('emailNotifications', value);
    state = state.copyWith(emailNotifications: value);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    int themeIndex = 0;
    if (mode == ThemeMode.light) themeIndex = 1;
    if (mode == ThemeMode.dark) themeIndex = 2;
    await prefs.setInt('themeMode', themeIndex);
    
    state = state.copyWith(themeMode: mode);
  }

  Future<void> toggleDarkMode(bool isDark) async {
    await setThemeMode(isDark ? ThemeMode.dark : ThemeMode.light);
  }

  Future<void> setLocale(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('languageCode', languageCode);
    state = state.copyWith(locale: Locale(languageCode));
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier();
});
