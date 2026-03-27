import 'package:flutter/material.dart';

enum AppTheme { light, dark, warm, eyeCare }

class AppThemeData {
  final ThemeData themeData;
  final String name;
  final String description;

  AppThemeData({
    required this.themeData,
    required this.name,
    required this.description,
  });
}

class AppThemes {
  static AppThemeData getLightTheme() {
    return AppThemeData(
      themeData: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFFAFAFA), // 浅灰色背景，不是纯白
        cardColor: Colors.white,
        textTheme: const TextTheme(
          bodyLarge: TextStyle(
            fontSize: 18,
            height: 1.5,
            letterSpacing: 0.5,
            color: Color(0xFF212121), // 深灰色文本，确保对比度
          ),
          bodyMedium: TextStyle(
            fontSize: 16,
            height: 1.5,
            letterSpacing: 0.5,
            color: Color(0xFF212121),
          ),
          titleLarge: TextStyle(
            fontSize: 22,
            height: 1.3,
            fontWeight: FontWeight.bold,
            color: Color(0xFF000000),
          ),
        ),
      ),
      name: 'Light',
      description: 'Classic light theme',
    );
  }

  static AppThemeData getDarkTheme() {
    return AppThemeData(
      themeData: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF1A1A1A),
        cardColor: const Color(0xFF2A2A2A),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(
            fontSize: 18,
            height: 1.5,
            letterSpacing: 0.5,
            color: Color(0xFFE0E0E0),
          ),
        ),
      ),
      name: 'Dark',
      description: 'Comfortable dark mode',
    );
  }

  static AppThemeData getWarmTheme() {
    return AppThemeData(
      themeData: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.amber,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F0E8),
        cardColor: const Color(0xFFEFE8DC),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(
            fontSize: 18,
            height: 1.5,
            letterSpacing: 0.5,
            color: Color(0xFF3D2E20),
          ),
        ),
      ),
      name: 'Warm',
      description: 'Sepia warm tones',
    );
  }

  static AppThemeData getEyeCareTheme() {
    return AppThemeData(
      themeData: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0D3A0D),
        cardColor: const Color(0xFF1A521A),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(
            fontSize: 18,
            height: 1.5,
            letterSpacing: 0.5,
            color: Color(0xFFC8E6C9),
          ),
        ),
      ),
      name: 'Eye Care',
      description: 'Green eye protection',
    );
  }

  static AppThemeData getTheme(AppTheme theme) {
    switch (theme) {
      case AppTheme.dark:
        return getDarkTheme();
      case AppTheme.warm:
        return getWarmTheme();
      case AppTheme.eyeCare:
        return getEyeCareTheme();
      default:
        return getLightTheme();
    }
  }

  static List<AppThemeData> getAllThemes() {
    return [getLightTheme(), getDarkTheme(), getWarmTheme(), getEyeCareTheme()];
  }
}
