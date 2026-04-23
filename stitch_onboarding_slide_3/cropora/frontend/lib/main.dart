import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:frontend/l10n/app_localizations.dart';
import 'core/constants.dart';
import 'features/auth/login_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/settings_provider.dart';

void main() {
  runApp(const ProviderScope(child: CropOraApp()));
}

class CropOraApp extends ConsumerWidget {
  const CropOraApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    
    final lightTheme = ThemeData(
      scaffoldBackgroundColor: AppColorsLight.background,
      colorScheme: const ColorScheme.light(
        primary: AppColorsLight.primary,
        surface: AppColorsLight.surface,
        onSurface: AppColorsLight.textPrimary,
      ),
      textTheme: GoogleFonts.interTextTheme(
        Theme.of(context).textTheme.apply(
          bodyColor: AppColorsLight.textPrimary,
          displayColor: AppColorsLight.textPrimary,
        ),
      ),
      useMaterial3: true,
    );

    final darkTheme = ThemeData(
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
      ),
      textTheme: GoogleFonts.interTextTheme(
        Theme.of(context).textTheme.apply(
          bodyColor: AppColors.textPrimary,
          displayColor: AppColors.textPrimary,
        ),
      ),
      useMaterial3: true,
    );

    return MaterialApp(
      title: 'CropOra',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: settings.themeMode,
      locale: settings.locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', ''),
        Locale('hi', ''),
        Locale('te', ''),
        Locale('ml', ''),
        Locale('ta', ''),
        Locale('kn', ''),
        Locale('pa', ''),
      ],
      home: const InitialScreen(),
    );
  }
}

class InitialScreen extends ConsumerWidget {
  const InitialScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // For now, redirect to Login
    return const LoginScreen();
  }
}
