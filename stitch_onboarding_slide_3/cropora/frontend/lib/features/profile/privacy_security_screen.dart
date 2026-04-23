import 'package:flutter/material.dart';
import '../../core/constants.dart';

class PrivacySecurityScreen extends StatelessWidget {
  const PrivacySecurityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy & Security'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.security, size: 80, color: AppColors.primaryLight),
            const SizedBox(height: 16),
            const Text(
              'Your data is secure',
              style: AppTextStyles.heading2,
            ),
            const SizedBox(height: 8),
            const Text(
              'We value your privacy.',
              style: AppTextStyles.body1,
            ),
          ],
        ),
      ),
    );
  }
}
