// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/constants.dart';

void main() {
  test('AppColors and AppTextStyles initialization test', () {
    // Verify core brand colors
    expect(AppColors.background, const Color(0xFF141F17));
    expect(AppColors.primary, const Color(0xFF2E7A3C));

    // Verify typography
    expect(AppTextStyles.heading1.fontSize, 28);
    expect(AppTextStyles.heading1.fontFamily, 'Inter');
    
    // Verify API configurations
    expect(ApiConstants.baseUrl, isNotEmpty);
  });
}
