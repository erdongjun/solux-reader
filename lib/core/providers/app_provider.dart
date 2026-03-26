import 'package:flutter/foundation.dart';
import '../../core/database/database_helper.dart';
import '../../models/book.dart';

class AppProvider with ChangeNotifier {
  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  String? _currentError;
  String? get currentError => _currentError;

  Book? _demoBook;
  Book? get demoBook => _demoBook;

  AppProvider() {
    initialize();
  }

  Future<void> initialize() async {
    try {
      await DatabaseHelper.instance.db;
      _isInitialized = true;
      _currentError = null;

      _createDemoBook();

      notifyListeners();
    } catch (e) {
      _currentError = e.toString();
      notifyListeners();
    }
  }

  void _createDemoBook() {
    final demoContent = '''
# Flutter 本地阅读器

欢迎使用本地阅读器！

这是一款基于 Flutter 开发的本地电子书阅读器，参考微信读书 UI 设计，提供了优美的阅读体验。

## 主要功能

- 多格式支持：TXT, Markdown, PDF
- 四种主题模式：明亮、深色、暖色、护眼
- 阅读设置：字体大小、行高、边距调整
- 阅读进度自动保存
- 搜索功能
- 书签功能
- 高亮标注
- 文字转语音 (TTS)

## 使用方法

1. 点击右下角的 + 号导入书籍
2. 点击书籍卡片开始阅读
3. 在阅读界面点击屏幕显示控制栏
4. 点击设置按钮自定义阅读主题
5. 使用手势左右滑动翻页

## 技术栈

- Flutter
- Provider 状态管理
- SQLite 数据库
- Material Design 3 UI

感谢使用本应用！
''';

    _demoBook = Book(
      id: -1,
      title: '欢迎使用阅读器',
      author: 'Demo Book',
      filePath: 'demo://welcome',
      fileType: 'md',
      totalPages: 5,
      totalChapters: 3,
      fileSize: 2048,
      addedDate: DateTime.now().millisecondsSinceEpoch,
      lastReadDate: DateTime.now().millisecondsSinceEpoch,
    );

    _demoContent = demoContent;
  }

  static String? _demoContent;
  static String? get demoContent => _demoContent;

  void clearError() {
    _currentError = null;
    notifyListeners();
  }
}
