import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants.dart';
import '../../shared/widgets.dart';
import 'package:frontend/l10n/app_localizations.dart';

import '../../core/settings_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final loc = AppLocalizations.of(context);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    
    // We get text colors from theme so they invert correctly in Light mode
    final textColor = Theme.of(context).textTheme.bodyLarge?.color ?? AppColors.textPrimary;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final secondaryTextColor = Theme.of(context).textTheme.bodySmall?.color ?? AppColors.textSecondary;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back_ios, color: textColor),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 8),
                  Text(loc?.settingsTitle ?? 'Settings', style: AppTextStyles.heading2.copyWith(color: textColor)),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(loc?.preferencesSection ?? 'Preferences', style: AppTextStyles.caption.copyWith(color: primaryColor)),
                    const SizedBox(height: 16),
                    GlassCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _buildSwitchTile(
                            loc?.pushNotifications ?? 'Push Notifications',
                            settings.pushNotifications,
                            (val) => ref.read(settingsProvider.notifier).setPushNotifications(val),
                            textColor,
                            primaryColor
                          ),
                          const Divider(color: AppColors.surfaceHighlight, height: 24),
                          _buildSwitchTile(
                            loc?.emailNotifications ?? 'Email Notifications',
                            settings.emailNotifications,
                            (val) => ref.read(settingsProvider.notifier).setEmailNotifications(val),
                            textColor,
                            primaryColor
                          ),
                          const Divider(color: AppColors.surfaceHighlight, height: 24),
                          _buildSwitchTile(
                            loc?.darkMode ?? 'Dark Mode',
                            settings.themeMode == ThemeMode.dark || (settings.themeMode == ThemeMode.system && isDark),
                            (val) => ref.read(settingsProvider.notifier).toggleDarkMode(val),
                            textColor,
                            primaryColor
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    Text(loc?.aboutSection ?? 'About', style: AppTextStyles.caption.copyWith(color: primaryColor)),
                    const SizedBox(height: 16),
                    GlassCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _buildListTile(loc?.language ?? 'Language', settings.locale.languageCode.toUpperCase(), textColor, secondaryTextColor),
                          const Divider(color: AppColors.surfaceHighlight, height: 24),
                          _buildListTile(loc?.privacyPolicy ?? 'Privacy Policy', null, textColor, secondaryTextColor),
                          const Divider(color: AppColors.surfaceHighlight, height: 24),
                          _buildListTile(loc?.termsOfService ?? 'Terms of Service', null, textColor, secondaryTextColor),
                          const Divider(color: AppColors.surfaceHighlight, height: 24),
                          _buildListTile(loc?.appVersion ?? 'App Version', '1.0.0 (Build 42)', textColor, secondaryTextColor),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile(String title, bool value, ValueChanged<bool> onChanged, Color textColor, Color primaryColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: AppTextStyles.body1.copyWith(color: textColor)),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: primaryColor,
        ),
      ],
    );
  }

  Widget _buildListTile(String title, String? trailingText, Color textColor, Color secondaryTextColor) {
    return InkWell(
      onTap: () {
        final loc = AppLocalizations.of(context);
        if (trailingText == null) {
          _showDocumentDialog(title);
        } else if (title == (loc?.language ?? 'Language')) {
          _showLanguageDialog();
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: AppTextStyles.body1.copyWith(color: textColor)),
            if (trailingText != null)
              Text(trailingText, style: AppTextStyles.body2.copyWith(color: secondaryTextColor))
            else
              Icon(Icons.arrow_forward_ios, size: 16, color: secondaryTextColor),
          ],
        ),
      ),
    );
  }

  void _showDocumentDialog(String title) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.surface,
          title: Text(title, style: AppTextStyles.heading3.copyWith(color: Theme.of(context).colorScheme.onSurface)),
          content: SingleChildScrollView(
            child: Text(
              'This is a placeholder for the $title.\n\nCropOra is committed to ensuring your privacy and data security. We do not sell your farming data to third parties. All soil analysis and crop recommendations are processed securely.',
              style: AppTextStyles.body2.copyWith(color: Theme.of(context).textTheme.bodySmall?.color),
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('Close', style: TextStyle(color: Theme.of(context).colorScheme.primary)),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.surface,
          title: Text('Select Language', style: AppTextStyles.heading3),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildLanguageOption('English', 'en'),
              _buildLanguageOption('हिन्दी', 'hi'),
              _buildLanguageOption('తెలుగు', 'te'),
              _buildLanguageOption('മലയാളം', 'ml'),
              _buildLanguageOption('தமிழ்', 'ta'),
              _buildLanguageOption('ಕನ್ನಡ', 'kn'),
              _buildLanguageOption('ਪੰਜਾਬੀ', 'pa'),
            ],
          ),
        );
      }
    );
  }

  Widget _buildLanguageOption(String displayName, String code) {
    return ListTile(
      title: Text(displayName, style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
      onTap: () {
        ref.read(settingsProvider.notifier).setLocale(code);
        Navigator.pop(context);
      },
    );
  }
}
