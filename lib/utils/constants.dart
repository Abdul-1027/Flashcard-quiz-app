// utils/constants.dart

import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF6C63FF);
  static const Color primaryLight = Color(0xFFEEEDFE);
  static const Color primaryDark = Color(0xFF4B44CC);
  static const Color accent = Color(0xFFFF6584);
  static const Color success = Color(0xFF43D98A);
  static const Color background = Color(0xFFF5F5FF);
  static const Color surface = Colors.white;
  static const Color border = Color(0xFFE8E8F0);
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6C6C80);
  static const Color textHint = Color(0xFFADADC0);
}

class AppCategories {
  static const List<String> categories = [
    'General',
    'Technology',
    'Science',
    'Geography',
    'History',
    'Literature',
    'Mathematics',
    'Other',
  ];

  static Color getCategoryColor(String category) {
    const map = {
      'General': Color(0xFF6C63FF),
      'Technology': Color(0xFF378ADD),
      'Science': Color(0xFF1D9E75),
      'Geography': Color(0xFFBA7517),
      'History': Color(0xFFD4537E),
      'Literature': Color(0xFF7F77DD),
      'Mathematics': Color(0xFFE24B4A),
      'Other': Color(0xFF888780),
    };
    return map[category] ?? const Color(0xFF6C63FF);
  }
}