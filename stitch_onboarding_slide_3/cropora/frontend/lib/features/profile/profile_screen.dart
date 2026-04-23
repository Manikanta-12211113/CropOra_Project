import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants.dart';
import '../../shared/widgets.dart';
import '../auth/auth_provider.dart';
import '../auth/login_screen.dart';
import 'settings_screen.dart';
import 'notifications_screen.dart';
import 'privacy_security_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;
    
    final displayName = user?.name ?? 'Loading...';
    // Fallback email/phone since registration may just have phone
    final displayContact = user?.email ?? user?.phone ?? 'Connecting...';

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 40),
            const CircleAvatar(
              radius: 50,
              backgroundColor: AppColors.surfaceHighlight,
              child: Icon(Icons.person, size: 50, color: AppColors.primary),
            ),
            const SizedBox(height: 24),
            Text(
              displayName,
              style: AppTextStyles.heading1,
            ),
            const SizedBox(height: 8),
            Text(
              displayContact,
              style: AppTextStyles.body2,
            ),
            const SizedBox(height: 48),
            GlassCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  _buildProfileOption(context, Icons.settings, 'Settings'),
                  const Divider(color: AppColors.surfaceHighlight, height: 32),
                  _buildProfileOption(context, Icons.notifications, 'Notifications'),
                  const Divider(color: AppColors.surfaceHighlight, height: 32),
                  _buildProfileOption(context, Icons.security, 'Privacy & Security'),
                ],
              ),
            ),
            const Spacer(),
            PrimaryButton(
              text: 'Logout',
              icon: Icons.logout,
              onPressed: () async {
                await ref.read(authProvider.notifier).logout();
                if (context.mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
                  );
                }
              },
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileOption(BuildContext context, IconData icon, String label) {
    return InkWell(
      onTap: () {
        if (label == 'Settings') {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
        } else if (label == 'Notifications') {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen()));
        } else if (label == 'Privacy & Security') {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacySecurityScreen()));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$label coming soon!')),
          );
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primaryLight, size: 24),
            const SizedBox(width: 16),
            Text(label, style: AppTextStyles.body1),
            const Spacer(),
            const Icon(Icons.arrow_forward_ios, color: AppColors.textSecondary, size: 16),
          ],
        ),
      ),
    );
  }
}
