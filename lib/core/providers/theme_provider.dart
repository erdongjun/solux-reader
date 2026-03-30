import 'package:flutter/material.dart';

enum AppThemeMode { light, dark, warm, eyeCare }

enum ReadingMode { scroll, page }

enum TextAlignment { left, center, right, justify }

enum ScrollDirection { horizontal, vertical }

class ThemeProvider with ChangeNotifier {
  AppThemeMode _themeMode = AppThemeMode.light;
  AppThemeMode get themeMode => _themeMode;

  double _fontSize = 18.0;
  double get fontSize => _fontSize;

  String _fontFamily = 'Roboto';
  String get fontFamily => _fontFamily;

  double _lineHeight = 1.5;
  double get lineHeight => _lineHeight;

  double _letterSpacing = 0.5;
  double get letterSpacing => _letterSpacing;

  double _horizontalMargin = 16.0;
  double get horizontalMargin => _horizontalMargin;

  double _verticalMargin = 24.0;
  double get verticalMargin => _verticalMargin;

  // 新增设置
  double _paragraphSpacing = 1.0;
  double get paragraphSpacing => _paragraphSpacing;

  double _firstLineIndent = 0.0;
  double get firstLineIndent => _firstLineIndent;

  TextAlignment _textAlign = TextAlignment.left;
  TextAlignment get textAlign => _textAlign;

  ReadingMode _readingMode = ReadingMode.scroll;
  ReadingMode get readingMode => _readingMode;

  double _autoScrollSpeed = 1.0;
  double get autoScrollSpeed => _autoScrollSpeed;

  ScrollDirection _scrollDirection = ScrollDirection.horizontal;
  ScrollDirection get scrollDirection => _scrollDirection;

  ThemeProvider() {
    loadSettings();
  }

  void setThemeMode(AppThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  void setFontSize(double size) {
    _fontSize = size.clamp(12.0, 32.0);
    notifyListeners();
  }

  void setFontFamily(String family) {
    _fontFamily = family;
    notifyListeners();
  }

  void setLineHeight(double height) {
    _lineHeight = height.clamp(1.2, 2.0);
    notifyListeners();
  }

  void setLetterSpacing(double spacing) {
    _letterSpacing = spacing.clamp(0.0, 2.0);
    notifyListeners();
  }

  void setMargins(double horizontal, double vertical) {
    _horizontalMargin = horizontal;
    _verticalMargin = vertical;
    notifyListeners();
  }

  void setParagraphSpacing(double spacing) {
    _paragraphSpacing = spacing.clamp(0.8, 2.0);
    notifyListeners();
  }

  void setFirstLineIndent(double indent) {
    _firstLineIndent = indent.clamp(0.0, 50.0);
    notifyListeners();
  }

  void setTextAlignment(TextAlignment alignment) {
    _textAlign = alignment;
    notifyListeners();
  }

  void setReadingMode(ReadingMode mode) {
    _readingMode = mode;
    notifyListeners();
  }

  void setAutoScrollSpeed(double speed) {
    _autoScrollSpeed = speed.clamp(0.5, 10.0);
    notifyListeners();
  }

  void setScrollDirection(ScrollDirection direction) {
    _scrollDirection = direction;
    notifyListeners();
  }

  void resetToDefaults() {
    _themeMode = AppThemeMode.light;
    _fontSize = 18.0;
    _fontFamily = 'Roboto';
    _lineHeight = 1.5;
    _letterSpacing = 0.5;
    _horizontalMargin = 16.0;
    _verticalMargin = 24.0;
    _paragraphSpacing = 1.0;
    _firstLineIndent = 0.0;
    _textAlign = TextAlignment.left;
    _readingMode = ReadingMode.scroll;
    _autoScrollSpeed = 1.0;
    _scrollDirection = ScrollDirection.horizontal;
    notifyListeners();
  }

  Future<void> loadSettings() async {}

  Future<void> saveSettings() async {}

  ThemeData getTheme() {
    switch (_themeMode) {
      case AppThemeMode.dark:
        return _buildDarkTheme();
      case AppThemeMode.warm:
        return _buildWarmTheme();
      case AppThemeMode.eyeCare:
        return _buildEyeCareTheme();
      default:
        return _buildLightTheme();
    }
  }

  ThemeData _buildLightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.blue,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: Colors.white,
      cardColor: Colors.white,
      textTheme: TextTheme(
        bodyLarge: TextStyle(
          fontSize: _fontSize,
          fontFamily: _fontFamily,
          height: _lineHeight,
          letterSpacing: _letterSpacing,
          color: Colors.black87,
        ),
      ),
    );
  }

  ThemeData _buildDarkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.blue,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: const Color(0xFF1A1A1A),
      cardColor: const Color(0xFF2A2A2A),
      textTheme: TextTheme(
        bodyLarge: TextStyle(
          fontSize: _fontSize,
          fontFamily: _fontFamily,
          height: _lineHeight,
          letterSpacing: _letterSpacing,
          color: const Color(0xFFE0E0E0),
        ),
      ),
    );
  }

  ThemeData _buildWarmTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.amber,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: const Color(0xFFF5F0E8),
      cardColor: const Color(0xFFEFE8DC),
      textTheme: TextTheme(
        bodyLarge: TextStyle(
          fontSize: _fontSize,
          fontFamily: _fontFamily,
          height: _lineHeight,
          letterSpacing: _letterSpacing,
          color: const Color(0xFF3D2E20),
        ),
      ),
    );
  }

  ThemeData _buildEyeCareTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.green,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: const Color(0xFF0D3A0D),
      cardColor: const Color(0xFF1A521A),
      textTheme: TextTheme(
        bodyLarge: TextStyle(
          fontSize: _fontSize,
          fontFamily: _fontFamily,
          height: _lineHeight,
          letterSpacing: _letterSpacing,
          color: const Color(0xFFC8E6C9),
        ),
      ),
    );
  }
}
