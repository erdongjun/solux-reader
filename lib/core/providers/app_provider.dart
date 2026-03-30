import 'package:flutter/foundation.dart';
import '../../core/database/database_helper.dart';
import '../../models/book.dart';

class AppProvider with ChangeNotifier {
  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  String? _currentError;
  String? get currentError => _currentError;

  List<Book> _demoBooks = [];
  List<Book> get demoBooks => _demoBooks;

  Map<int, String> _demoContents = {};
  String? getDemoContent(int bookId) => _demoContents[bookId];

  AppProvider() {
    initialize();
  }

  Future<void> initialize() async {
    try {
      _createDemoBooks();

      if (!kIsWeb) {
        await DatabaseHelper.instance.db;
      } else {
        // On web, we skip database for now.
        // In a real app, we would use a web-compatible database.
        print('Running on web: Skipping database initialization');
      }

      _isInitialized = true;
      _currentError = null;

      notifyListeners();
    } catch (e) {
      _currentError = e.toString();
      notifyListeners();
    }
  }

  void _createDemoBooks() {
    _demoBooks.clear();
    _demoContents.clear();
    
    // Markdown Demo Book
    final markdownContent = _getMarkdownDemoContent();
    _demoContents[-1] = markdownContent;
    _demoBooks.add(
      Book(
        id: -1,
        title: '欢迎使用阅读器',
        author: 'Demo Book',
        filePath: 'demo://welcome',
        fileType: 'md',
        totalPages: 8,
        totalChapters: 5,
        fileSize: 2048,
        addedDate: DateTime.now().millisecondsSinceEpoch,
        lastReadDate: DateTime.now().millisecondsSinceEpoch,
      ),
    );

    // TXT Demo Book
    final txtContent = _getTxtDemoContent();
    _demoContents[-2] = txtContent;
    _demoBooks.add(
      Book(
        id: -2,
        title: '唐诗三百首',
        author: '蘅塘退士',
        filePath: 'demo://tang_poems',
        fileType: 'txt',
        totalPages: 12,
        totalChapters: 6,
        fileSize: 4096,
        addedDate: DateTime.now().millisecondsSinceEpoch,
        lastReadDate: DateTime.now().millisecondsSinceEpoch,
      ),
    );

    // PDF Demo Book (simulated text content)
    final pdfContent = _getPdfDemoContent();
    _demoContents[-3] = pdfContent;
    _demoBooks.add(
      Book(
        id: -3,
        title: 'Flutter入门教程',
        author: 'Google Team',
        filePath: 'demo://flutter_guide',
        fileType: 'pdf',
        totalPages: 15,
        totalChapters: 7,
        fileSize: 8192,
        addedDate: DateTime.now().millisecondsSinceEpoch,
        lastReadDate: DateTime.now().millisecondsSinceEpoch,
      ),
    );

    // Word Demo Book (simulated text content)
    final wordContent = _getWordDemoContent();
    _demoContents[-4] = wordContent;
    _demoBooks.add(
      Book(
        id: -4,
        title: '编程思想与实践',
        author: '技术专家',
        filePath: 'demo://programming_thinking',
        fileType: 'docx',
        totalPages: 10,
        totalChapters: 5,
        fileSize: 6144,
        addedDate: DateTime.now().millisecondsSinceEpoch,
        lastReadDate: DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }

  String _getMarkdownDemoContent() {
    return '''
# Flutter 本地阅读器

欢迎使用本地阅读器！

这是一款基于 Flutter 开发的本地电子书阅读器，参考微信读书 UI 设计，提供了优美的阅读体验。

## 主要功能

- 多格式支持：TXT, Markdown, PDF, Word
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

## 为什么选择 Flutter？

Flutter 是 Google 推出的跨平台移动应用开发框架，具有以下优势：

1. **高性能**：使用 Skia 渲染引擎，提供流畅的用户体验
2. **热重载**：开发过程中可以快速预览修改效果
3. **丰富的组件库**：Material Design 和 Cupertino 风格的组件
4. **跨平台**：一套代码支持 iOS、Android、Web、桌面平台

## 感谢使用

感谢您选择本应用，祝您阅读愉快！
''';
  }

  String _getTxtDemoContent() {
    return '''
作者: 蘅塘退士

唐诗三百首 - 经典选读

春晓
春眠不觉晓，处处闻啼鸟。
夜来风雨声，花落知多少。

静夜思
床前明月光，疑是地上霜。
举头望明月，低头思故乡。

登鹳雀楼
白日依山尽，黄河入海流。
欲穷千里目，更上一层楼。

望庐山瀑布
日照香炉生紫烟，遥看瀑布挂前川。
飞流直下三千尺，疑是银河落九天。

绝句
两个黄鹂鸣翠柳，一行白鹭上青天。
窗含西岭千秋雪，门泊东吴万里船。

春夜喜雨
好雨知时节，当春乃发生。
随风潜入夜，润物细无声。

望天门山
天门中断楚江开，碧水东流至此回。
两岸青山相对出，孤帆一片日边来。

早发白帝城
朝辞白帝彩云间，千里江陵一日还。
两岸猿声啼不住，轻舟已过万重山。

赠汪伦
李白乘舟将欲行，忽闻岸上踏歌声。
桃花潭水深千尺，不及汪伦送我情。

江雪
千山鸟飞绝，万径人踪灭。
孤舟蓑笠翁，独钓寒江雪。

以上是唐诗三百首中的经典名篇，这些诗作语言优美，意境深远，是中华文化的瑰宝。通过阅读这些作品，我们可以感受到古人的智慧和情感。
''';
  }

  String _getPdfDemoContent() {
    return '''
Flutter 入门教程

第一章：Flutter 简介

Flutter 是 Google 推出的跨平台移动应用开发框架。它允许开发者使用 Dart 语言编写代码，然后编译成原生应用，运行在 iOS、Android、Web 和桌面平台上。

Flutter 的核心特性包括：
- 热重载：快速查看代码修改效果
- 丰富的组件：Material Design 和 Cupertino 风格
- 高性能：使用 Skia 渲染引擎
- 跨平台：一次编写，多处运行

第二章：环境搭建

要开始使用 Flutter，你需要：
1. 安装 Flutter SDK
2. 配置环境变量
3. 安装 Android Studio 或 VS Code
4. 安装 Dart 插件和 Flutter 插件

第三章：第一个应用

创建第一个 Flutter 应用非常简单：
1. 运行 flutter create my_app
2. 进入项目目录 cd my_app
3. 运行应用 flutter run

第四章：Widget 介绍

Flutter 的核心概念是 Widget。Widget 是 Flutter 应用的构建块。每个 Widget 都是不可变的，描述了 UI 的一部分。

常用的 Widget 包括：
- Text：显示文本
- Container：容器组件
- Column：垂直排列
- Row：水平排列
- Image：显示图片
- ListView：列表视图

第五章：状态管理

Flutter 提供了多种状态管理方案：
- setState：简单的状态管理
- Provider：推荐的状态管理方案
- BLoC：基于流的状态管理
- Riverpod：Provider 的改进版

第六章：网络请求

使用 Dart 的 http 包可以轻松发送网络请求。记住添加 http 依赖到 pubspec.yaml 文件中。

第七章：数据库集成

Flutter 支持多种数据库：
- SQLite：轻量级关系型数据库
- Hive：快速、轻量的 NoSQL 数据库
- Firebase：云端数据库服务

第八章：最佳实践

开发 Flutter 应用时的最佳实践：
- 使用 const 构造函数
- 避免过度使用 setState
- 合理使用 Provider
- 代码规范和注释
- 单元测试和集成测试

通过本教程，你已经了解了 Flutter 的基础知识。接下来可以深入学习各个主题，构建自己的 Flutter 应用。
''';
  }

  String _getWordDemoContent() {
    return '''
Chapter 1: 编程思想概述

编程不仅仅是编写代码，更是一种思维方式。良好的编程思想能够帮助我们设计出优雅、高效、可维护的软件系统。

编程的核心要素包括：
1. 问题分析能力
2. 逻辑思维能力
3. 抽象思维能力
4. 系统设计能力

Chapter 2: 基本编程原则

在软件开发过程中，有一些基本的原则需要遵循：

单一职责原则 (SRP)
一个类应该只有一个引起它变化的原因。这意味着每个模块或类都应该专注于单一的功能。

开闭原则 (OCP)
软件实体应该对扩展开放，对修改关闭。这意味着在不修改现有代码的情况下，可以通过扩展来增加新功能。

里氏替换原则 (LSP)
子类对象必须能够替换父类对象而不破坏程序的正确性。

接口隔离原则 (ISP)
客户端不应该依赖它不需要的接口。应该将大接口拆分为多个更小、更具体的接口。

依赖倒置原则 (DIP)
高层模块不应该依赖低层模块，两者都应该依赖抽象。抽象不应该依赖细节，细节应该依赖抽象。

Chapter 3: 设计模式简介

设计模式是软件开发中常见问题的可重用解决方案。常见的设计模式包括：

创建型模式
- 工厂模式
- 单例模式
- 建造者模式
- 原型模式

结构型模式
- 适配器模式
- 装饰器模式
- 代理模式
- 外观模式

行为型模式
- 观察者模式
- 策略模式
- 命令模式
- 状态模式

Chapter 4: 实践中的思考

在实际开发中，我们需要根据具体问题选择合适的解决方案。以下是一些建议：

首先理解问题
在开始编码之前，充分理解问题的本质和需求。

设计方案
根据需求和约束条件，设计合理的解决方案。

编写清晰代码
代码不仅要正确，还要清晰易懂。适当的注释和命名很重要。

测试验证
编写测试用例，确保代码的正确性和稳定性。

持续优化
在保证功能正确的前提下，不断优化性能和用户体验。

Chapter 5: 总结与展望

编程思想是一个需要不断学习和实践的过程。通过理论学习和实际项目经验，我们能够不断提高自己的编程能力。

未来编程的发展趋势：
- 人工智能辅助编程
- 低代码/无代码开发
- 云原生应用
- 跨平台开发

保持学习的这些态度，跟上技术发展的步伐，是每个程序员都应该做到的。
''';
  }

  void clearError() {
    _currentError = null;
    notifyListeners();
  }
}
