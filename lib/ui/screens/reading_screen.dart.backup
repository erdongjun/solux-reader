import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../../models/book.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/reading_provider.dart';
import '../../models/bookmark.dart';

class ReadingScreen extends StatefulWidget {
  final Book book;
  final String content;

  const ReadingScreen({super.key, required this.book, required this.content});

  @override
  State<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends State<ReadingScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _isBookmarked = false;
  bool _showControls = false;
  int _currentPage = 1;
  double _readingProgress = 0.0;
  late List<String> _pages;
  late int _totalPages;

  @override
  void initState() {
    super.initState();
    _pages = _calculatePages();
    _totalPages = _pages.length;
    _scrollController.addListener(_onScroll);

    if (widget.book.id != null && widget.book.id! > 0) {
      _loadBookmarks();
    }
  }

  List<String> _calculatePages() {
    final content = widget.content;

    if (content.trim().isEmpty) {
      return ['暂无内容，请导入书籍文件'];
    }

    // 根据文件类型调整分页策略
    final wordsPerPage = _getWordsPerPage();
    final plainText = _getPlainText(content);
    final words = plainText
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();

    if (words.isEmpty) {
      return ['暂无内容，请导入书籍文件'];
    }

    final pages = <String>[];

    for (var i = 0; i < words.length; i += wordsPerPage) {
      final end = (i + wordsPerPage < words.length)
          ? i + wordsPerPage
          : words.length;
      final pageContent = words.sublist(i, end).join(' ');
      pages.add(pageContent);
    }

    return pages;
  }

  int _getWordsPerPage() {
    switch (widget.book.fileType.toLowerCase()) {
      case 'md':
        return 350; // Markdown 格式需要较少的词数
      case 'txt':
        return 400; // TXT 格式标准
      case 'pdf':
        return 450; // PDF 格式可能内容较长
      case 'docx':
        return 400; // Word 文档标准
      default:
        return 400;
    }
  }

  String _getPlainText(String content) {
    switch (widget.book.fileType.toLowerCase()) {
      case 'md':
        // Markdown: 移除格式符号
        return content.replaceAll(RegExp(r'[#*`\-\[\]\(\)<>]'), ' ');
      case 'txt':
        // TXT: 直接使用
        return content;
      case 'pdf':
      case 'docx':
        // PDF 和 Word: 已经是纯文本
        return content;
      default:
        return content;
    }
  }

  void _onScroll() {
    if (_scrollController.hasClients) {
      final maxScroll = _scrollController.position.maxScrollExtent;
      final currentScroll = _scrollController.position.pixels;

      if (maxScroll > 0) {
        setState(() {
          _readingProgress = currentScroll / maxScroll;
          _currentPage = ((_readingProgress * _totalPages).round() + 1).clamp(
            1,
            _totalPages,
          );
        });
      }
    }
  }

  Future<void> _loadBookmarks() async {
    if (widget.book.id == null) return;
    final readingProvider = context.read<ReadingProvider>();
    await readingProvider.loadBookmarks(widget.book.id!);
    await readingProvider.loadChapters(widget.book.id!);

    setState(() {
      _isBookmarked = readingProvider.bookmarks
          .where((b) => b.bookId == widget.book.id)
          .isNotEmpty;
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });
  }

  void _previousPage() {
    if (_scrollController.hasClients && _scrollController.position.pixels > 0) {
      final newPosition =
          _scrollController.position.pixels -
          MediaQuery.of(context).size.height;
      _scrollController.animateTo(
        newPosition.clamp(0.0, _scrollController.position.maxScrollExtent),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _nextPage() {
    if (_scrollController.hasClients) {
      final maxScroll = _scrollController.position.maxScrollExtent;
      final newPosition =
          _scrollController.position.pixels +
          MediaQuery.of(context).size.height;
      _scrollController.animateTo(
        newPosition.clamp(0.0, maxScroll),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _showSettingsBottomSheet() {
    setState(() {
      _showControls = false;
    });

    showModalBottomSheet(
      context: context,
      builder: (context) => Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return Container(
            padding: MediaQuery.of(context).viewInsets,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '阅读设置',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _buildFontSizeSlider(themeProvider),
                  const SizedBox(height: 16),
                  _buildLineHeightSlider(themeProvider),
                  const SizedBox(height: 16),
                  _buildThemeSelector(themeProvider),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFontSizeSlider(ThemeProvider themeProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('字体大小'),
            Text('${themeProvider.fontSize.toInt()}'),
          ],
        ),
        Slider(
          value: themeProvider.fontSize,
          min: 12,
          max: 32,
          divisions: 20,
          label: '${themeProvider.fontSize.toInt()}',
          onChanged: (value) {
            themeProvider.setFontSize(value);
          },
        ),
      ],
    );
  }

  Widget _buildLineHeightSlider(ThemeProvider themeProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('行高'),
            Text(themeProvider.lineHeight.toStringAsFixed(1)),
          ],
        ),
        Slider(
          value: themeProvider.lineHeight,
          min: 1.2,
          max: 2.0,
          divisions: 8,
          label: themeProvider.lineHeight.toStringAsFixed(1),
          onChanged: (value) {
            themeProvider.setLineHeight(value);
          },
        ),
      ],
    );
  }

  Widget _buildThemeSelector(ThemeProvider themeProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('主题'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: AppThemeMode.values.map((mode) {
            final isSelected = themeProvider.themeMode == mode;
            return ChoiceChip(
              label: Text(_getThemeName(mode)),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  themeProvider.setThemeMode(mode);
                }
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  String _getThemeName(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.dark:
        return '深色';
      case AppThemeMode.warm:
        return '暖色';
      case AppThemeMode.eyeCare:
        return '护眼';
      default:
        return '亮色';
    }
  }

  Future<void> _toggleBookmark() async {
    if (widget.book.id == null) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Demo 书籍无法添加书签')));
      }
      return;
    }

    final readingProvider = context.read<ReadingProvider>();

    if (_isBookmarked) {
      final bookmark = readingProvider.bookmarks.firstWhere(
        (b) => b.bookId == widget.book.id,
      );
      await readingProvider.deleteBookmark(bookmark.id!);
      setState(() {
        _isBookmarked = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('书签已删除')));
      }
    } else {
      final bookmark = Bookmark(
        bookId: widget.book.id!,
        chapterId: 1,
        pageNumber: _currentPage,
        title: widget.book.title,
        createdDate: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      );
      await readingProvider.addBookmark(bookmark);
      setState(() {
        _isBookmarked = true;
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('书签已添加')));
      }
    }
  }

  void _showChapterBottomSheet() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Consumer<ReadingProvider>(
        builder: (context, readingProvider, child) {
          final chapters = readingProvider.chapters;

          return Container(
            height: MediaQuery.of(context).size.height * 0.6,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '章节目录',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (chapters.isEmpty)
                  const Center(child: Text('暂无章节'))
                else
                  Expanded(
                    child: ListView.builder(
                      itemCount: chapters.length,
                      itemBuilder: (context, index) {
                        final chapter = chapters[index];
                        return ListTile(
                          title: Text(chapter.title ?? '无标题'),
                          subtitle: Text('第 ${chapter.pageNumber ?? 1} 页'),
                          onTap: () {
                            _scrollController.animateTo(
                              chapter.contentOffset?.toDouble() ?? 0,
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                            Navigator.pop(context);
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildContentWidget(String content, TextStyle textStyle) {
    // 如果是 Markdown 文件，使用 Markdown 组件渲染
    if (widget.book.fileType.toLowerCase() == 'md') {
      return MarkdownBody(
        data: content,
        styleSheet: MarkdownStyleSheet(
          h1: textStyle.copyWith(
            fontSize: textStyle.fontSize! * 1.8,
            fontWeight: FontWeight.bold,
            height: 1.3,
          ),
          h2: textStyle.copyWith(
            fontSize: textStyle.fontSize! * 1.5,
            fontWeight: FontWeight.bold,
            height: 1.3,
          ),
          h3: textStyle.copyWith(
            fontSize: textStyle.fontSize! * 1.3,
            fontWeight: FontWeight.bold,
            height: 1.3,
          ),
          h4: textStyle.copyWith(
            fontSize: textStyle.fontSize! * 1.2,
            fontWeight: FontWeight.bold,
            height: 1.3,
          ),
          h5: textStyle.copyWith(
            fontSize: textStyle.fontSize! * 1.1,
            fontWeight: FontWeight.bold,
            height: 1.3,
          ),
          h6: textStyle.copyWith(
            fontSize: textStyle.fontSize!,
            fontWeight: FontWeight.bold,
            height: 1.3,
          ),
          p: textStyle.copyWith(height: textStyle.height! * 1.5),
          code: textStyle.copyWith(
            fontFamily: 'monospace',
            backgroundColor: textStyle.color?.withOpacity(0.1),
          ),
          codeblockDecoration: BoxDecoration(
            color: textStyle.color?.withOpacity(0.05),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: textStyle.color?.withOpacity(0.2) ?? Colors.grey,
            ),
          ),
          blockquote: textStyle.copyWith(
            fontStyle: FontStyle.italic,
            color: textStyle.color?.withOpacity(0.7),
          ),
          listBullet: textStyle,
          blockSpacing: 16,
          listIndent: 32,
        ),
      );
    }

    // 对于 TXT 文件，保留段落格式
    return RichText(
      text: TextSpan(children: _buildTextSpans(content, textStyle)),
    );
  }

  List<InlineSpan> _buildTextSpans(String text, TextStyle textStyle) {
    final spans = <InlineSpan>[];
    final paragraphs = text.split('\n');

    for (int i = 0; i < paragraphs.length; i++) {
      final paragraph = paragraphs[i];
      if (paragraph.isNotEmpty) {
        spans.add(TextSpan(text: paragraph, style: textStyle));
      }

      if (i < paragraphs.length - 1) {
        spans.add(
          TextSpan(
            text: '\n\n',
            style: TextStyle(height: textStyle.height! * 0.5),
          ),
        );
      }
    }

    return spans;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: _toggleControls,
        onLongPress: _showSettingsBottomSheet,
        child: Stack(
          children: [
            Consumer<ThemeProvider>(
              builder: (context, themeProvider, child) {
                final textStyle = TextStyle(
                  fontSize: themeProvider.fontSize,
                  fontFamily: themeProvider.fontFamily,
                  height: themeProvider.lineHeight,
                  letterSpacing: themeProvider.letterSpacing,
                );

                return SafeArea(
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    padding: EdgeInsets.symmetric(
                      horizontal: themeProvider.horizontalMargin,
                      vertical: themeProvider.verticalMargin,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ...List.generate(
                          _pages.length,
                          (index) => Padding(
                            padding: const EdgeInsets.only(bottom: 32),
                            child: _buildContentWidget(
                              _pages[index],
                              textStyle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            if (_showControls) _buildControlsOverlay(),
          ],
        ),
      ),
    );
  }

  Widget _buildControlsOverlay() {
    final progressPercent = (_readingProgress * 100).toStringAsFixed(0);

    return Container(
      color: Colors.black.withValues(alpha: 0.3),
      child: Column(
        children: [
          _buildTopBar(),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: _previousPage,
                    child: Container(color: Colors.transparent),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      '$_currentPage / $_totalPages',
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: _nextPage,
                    child: Container(color: Colors.transparent),
                  ),
                ),
              ],
            ),
          ),
          _buildBottomBar(progressPercent),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top,
        left: 16,
        right: 16,
        bottom: 16,
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.book.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                if (widget.book.fileType.isNotEmpty)
                  Text(
                    _getFileTypeName(),
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ).copyWith(color: Colors.white.withValues(alpha: 0.7)),
                  ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              _isBookmarked ? Icons.bookmark : Icons.bookmark_border,
              color: Colors.white,
            ),
            onPressed: _toggleBookmark,
          ),
        ],
      ),
    );
  }

  String _getFileTypeName() {
    switch (widget.book.fileType.toLowerCase()) {
      case 'md':
        return 'Markdown 文档';
      case 'txt':
        return 'TXT 文本';
      case 'pdf':
        return 'PDF 文档';
      case 'docx':
        return 'Word 文档';
      default:
        return widget.book.fileType.toUpperCase();
    }
  }

  Widget _buildBottomBar(String progressPercent) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: LinearProgressIndicator(
              value: _readingProgress,
              backgroundColor: Colors.white.withValues(alpha: 0.3),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(width: 16),
          Text(
            '$progressPercent%',
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.list, color: Colors.white),
            onPressed: _showChapterBottomSheet,
          ),
        ],
      ),
    );
  }
}
