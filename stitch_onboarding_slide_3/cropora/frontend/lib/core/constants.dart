import 'package:flutter/material.dart';

class AppColors {
  // Brand Colors matching the UI design exactly
  static const Color background = Color(0xFF1E3323); // Lighter Dark Greenish Black
  static const Color surface = Color(0xFF1B281F);
  static const Color surfaceHighlight = Color(0xFF24362A);
  
  static const Color primary = Color(0xFF2E7A3C); // Vibrant Green from buttons
  static const Color primaryLight = Color(0xFF42A054);
  
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFA1AFA5); // Muted grayish green
  
  // Specific item colors
  static const Color iconBackgroundSoil = Color(0xFF152A20);
  static const Color iconBackgroundCrop = Color(0xFF15212A);
  static const Color iconBackgroundFertilizer = Color(0xFF261D15);
  static const Color iconBackgroundReport = Color(0xFF1F1527);

  static const Color iconSoil = Color(0xFF2DC071);
  static const Color iconCrop = Color(0xFF2D88C0);
  static const Color iconFertilizer = Color(0xFFE88A31);
  static const Color iconReport = Color(0xFF9452E5);

  static const Color progressBackground = Color(0xFF2A3D30);
}

class AppColorsLight {
  static const Color background = Color(0xFFE8F5E9); // Light Green
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceHighlight = Color(0xFFE2EBE4);
  
  static const Color primary = Color(0xFF2E7A3C); 
  static const Color primaryLight = Color(0xFF42A054);
  
  static const Color textPrimary = Color(0xFF141F17);
  static const Color textSecondary = Color(0xFF5A6B5E); 
  
  static const Color iconBackgroundSoil = Color(0xFFE6F4EC);
  static const Color iconBackgroundCrop = Color(0xFFE6EBF4);
  static const Color iconBackgroundFertilizer = Color(0xFFF4EDE6);
  static const Color iconBackgroundReport = Color(0xFFEBE6F4);

  static const Color iconSoil = Color(0xFF2DC071);
  static const Color iconCrop = Color(0xFF2D88C0);
  static const Color iconFertilizer = Color(0xFFE88A31);
  static const Color iconReport = Color(0xFF9452E5);

  static const Color progressBackground = Color(0xFFD6E2D9);
}

class AppTextStyles {
  static const TextStyle heading1 = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
    fontFamily: 'Inter',
  );

  static const TextStyle heading2 = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    fontFamily: 'Inter',
  );

  static const TextStyle heading3 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    fontFamily: 'Inter',
  );

  static const TextStyle body1 = TextStyle(
    fontSize: 16,
    color: AppColors.textPrimary,
    fontFamily: 'Inter',
  );

  static const TextStyle body2 = TextStyle(
    fontSize: 14,
    color: AppColors.textSecondary,
    fontFamily: 'Inter',
  );

  static const TextStyle caption = TextStyle(
    fontSize: 12,
    color: AppColors.textSecondary,
    fontFamily: 'Inter',
  );
}

class ApiConstants {
  // Use local IP for physical phone testing
  static const String baseUrl = 'http://10.115.224.243:8000'; 
}
// class ApiConstants {
//   // Use local IP for physical phone testing
//   static const String baseUrl = 'http://10.115.224.243:8000'; 
// }
