import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF6C5CE7);
  static const Color primaryLight = Color(0xFFA29BFE);
  static const Color primaryDark = Color(0xFF5F3DC4);

  static const Color accent = Color(0xFF00B894);
  static const Color warning = Color(0xFFFD79A8);
  static const Color error = Color(0xFFFF7675);
  static const Color info = Color(0xFF74B9FF);

  static const Color background = Color(0xFFF5F6FA);
  static const Color surface = Colors.white;
  static const Color divider = Color(0xFFEEEEEE);

  static const Color textPrimary = Color(0xFF2D3436);
  static const Color textSecondary = Color(0xFF636E72);
  static const Color textTertiary = Color(0xFF95A5A6);

  // Category colors
  static const Map<String, Color> categoryColors = {
    'travel': Color(0xFF74B9FF),
    'accommodation': Color(0xFF55EFC4),
    'food': Color(0xFFFD79A8),
    'entertainment': Color(0xFFFFBE76),
    'shopping': Color(0xFFA29BFE),
    'other': Color(0xFF636E72),
    // For itinerary
    'stay': Color(0xFF55EFC4),
    'activity': Color(0xFFFFBE76),
  };
}

class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

class AppRadii {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
}
