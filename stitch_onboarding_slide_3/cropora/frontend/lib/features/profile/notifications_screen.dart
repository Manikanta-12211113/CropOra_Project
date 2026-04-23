import 'package:flutter/material.dart';
import '../../core/constants.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.notifications_active, size: 80, color: AppColors.primaryLight),
            const SizedBox(height: 16),
            const Text(
              'No new notifications',
              style: AppTextStyles.heading2,
            ),
            const SizedBox(height: 8),
            const Text(
              'You\'re all caught up!',
              style: AppTextStyles.body1,
            ),
          ],
        ),
      ),
    );
  }
}
