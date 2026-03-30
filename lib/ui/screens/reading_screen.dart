import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'dart:io';
import '../../models/book.dart';
import '../../models/chapter.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/reading_provider.dart';
import '../../models/bookmark.dart';

class ReadingScreen extends StatefulWidget {
  final Book book;
  final String content;
  final int initialPage;

  const ReadingScreen({
    super.key,
    required this.book,
    required this.content,
    this.initialPage = 1,
  });

  @override
  State<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends State<ReadingScreen> {
  late PageController _pageController;
  bool _isBookmarked = false;
  bool _showControls = false;
  int _currentPage = 1;
  double _readingProgress = 0.0;
  late List<String> _pages;
  late int _totalPages;
  double _lastFontSize = 0;
  List<Chapter> _parsedChapters = [];
  List<int> _pageStartOffsets = [];

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage;
    _pageController = PageController(initialPage: widget.initialPage - 1);
    // Initial calculation will happen in didChangeDependencies
    _pages = [];
    _totalPages = 0;
    _pageController.addListener(_onPageChanged);
    _parseChapters();

    if (widget.book.id != null && widget.book.id! > 0) {
      _loadBookmarks();
    }
  }

  void _parseChapters() {
    final content = widget.content;
    _parsedChapters.clear();
    
    // Pattern to match common chapter headings in TXT/Markdown
    // e.g. "第1章", "Chapter 1", "# Heading"
    final patterns = [
      RegExp(r'^第[一二三四五六七八九十百千万\d]+[章节篇].*$', multiLine: true),
      RegExp(r'^Chapter\s+\d+.*$', multiLine: true, caseSensitive: false),
      RegExp(r'^#{1,3}\s+.*$', multiLine: true), // Markdown headers
    ];

    final matches = <RegExpMatch>[];
    for (var pattern in patterns) {
      matches.addAll(pattern.allMatches(content));
    }
    
    // Sort matches by start position
    matches.sort((a, b) => a.start.compareTo(b.start));

    // Remove overlapping or duplicate matches
    final uniqueMatches = <RegExpMatch>[];
    if (matches.isNotEmpty) {
      uniqueMatches.add(matches[0]);
      for (int i = 1; i < matches.length; i++) {
        // Only add if this match starts after the previous one ends
        if (matches[i].start >= uniqueMatches.last.end) {
          uniqueMatches.add(matches[i]);
        }
      }
    }

    if (uniqueMatches.isEmpty) {
      _parsedChapters.add(Chapter(
        bookId: widget.book.id ?? 0,
        title: '全文',
        contentOffset: 0,
        contentLength: content.length,
        pageNumber: 1,
      ));
    } else {
      for (var i = 0; i < uniqueMatches.length; i++) {
        final match = uniqueMatches[i];
        final start = match.start;
        final end = (i < uniqueMatches.length - 1) ? uniqueMatches[i + 1].start : content.length;
        final title = content.substring(match.start, match.end).trim();
        
        _parsedChapters.add(Chapter(
          bookId: widget.book.id ?? 0,
          title: title,
          contentOffset: start,
          contentLength: end - start,
          pageNumber: 1, // Will be updated after paging
        ));
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final themeProvider = Provider.of<ThemeProvider>(context);
    if (_lastFontSize != themeProvider.fontSize) {
      _lastFontSize = themeProvider.fontSize;
      _recalculatePages(themeProvider.fontSize);
    }
  }

  void _recalculatePages(double fontSize) {
    final oldProgress = _readingProgress;
    final isFirstRun = _pages.isEmpty;
    setState(() {
      _pages = _calculatePages(fontSize);
      _totalPages = _pages.length;
      _updateChapterPageNumbers();

      // Attempt to restore progress
      if (_totalPages > 0) {
        int targetPageIndex;
        if (isFirstRun && widget.initialPage > 1) {
          targetPageIndex = (widget.initialPage - 1).clamp(0, _totalPages - 1);
        } else {
          targetPageIndex = (oldProgress * (_totalPages - 1)).round();
        }

        _currentPage = (targetPageIndex + 1).clamp(1, _totalPages);
        _readingProgress = targetPageIndex / (_totalPages > 1 ? _totalPages - 1 : 1);

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_pageController.hasClients) {
            _pageController.jumpToPage(targetPageIndex.clamp(0, _totalPages - 1));
          }
        });
      }
    });
  }

  void _updateChapterPageNumbers() {
    final updatedChapters = <Chapter>[];
    for (var chapter in _parsedChapters) {
      final offset = chapter.contentOffset ?? 0;
      int pageIndex = 0;
      for (int i = 0; i < _pageStartOffsets.length; i++) {
        if (_pageStartOffsets[i] <= offset) {
          pageIndex = i;
        } else {
          break;
        }
      }
      updatedChapters.add(chapter.copyWith(pageNumber: pageIndex + 1));
    }
    _parsedChapters = updatedChapters;
  }

  void _onPageChanged() {
    if (_pageController.hasClients && _pageController.page != null) {
      final newPage = _pageController.page!.round() + 1;
      setState(() {
        _currentPage = newPage;
        _readingProgress = _pageController.page! / (_totalPages > 1 ? _totalPages - 1 : 1);
        
        // Check if current page is bookmarked
        final readingProvider = context.read<ReadingProvider>();
        _isBookmarked = readingProvider.bookmarks.any(
          (b) => b.bookId == widget.book.id && b.pageNumber == _currentPage,
        );
      });
    }
  }

  List<String> _calculatePages(double fontSize) {
    final content = widget.content;

    if (content.trim().isEmpty) {
      _pageStartOffsets = [0];
      return ['暂无内容，请导入书籍文件'];
    }

    _pageStartOffsets.clear();
    final charsPerPage = _getCharsPerPage(fontSize);
    final lines = content.split('\n');
    final pages = <String>[];
    StringBuffer currentPageBuffer = StringBuffer();
    int currentCharsCount = 0;
    int currentCumulativeOffset = 0;

    for (var line in lines) {
      int lineLength = line.length;
      if (widget.book.fileType.toLowerCase() == 'md') {
        lineLength = line.replaceAll(RegExp(r'[#*`\-\[\]\(\)<>]'), '').length;
      }

      if (currentCharsCount + lineLength > charsPerPage && currentCharsCount > 0) {
        pages.add(currentPageBuffer.toString());
        _pageStartOffsets.add(currentCumulativeOffset - currentPageBuffer.length);
        currentPageBuffer = StringBuffer();
        currentCharsCount = 0;
      }

      if (lineLength > charsPerPage) {
        if (currentPageBuffer.isNotEmpty) {
          pages.add(currentPageBuffer.toString());
          _pageStartOffsets.add(currentCumulativeOffset - currentPageBuffer.length);
          currentPageBuffer = StringBuffer();
          currentCharsCount = 0;
        }

        String remainingLine = line;
        while (remainingLine.length > charsPerPage) {
          pages.add(remainingLine.substring(0, charsPerPage));
          _pageStartOffsets.add(currentCumulativeOffset);
          currentCumulativeOffset += charsPerPage;
          remainingLine = remainingLine.substring(charsPerPage);
        }
        currentPageBuffer.write(remainingLine);
        currentPageBuffer.write('\n');
        currentCharsCount = remainingLine.length;
        currentCumulativeOffset += remainingLine.length + 1;
      } else {
        currentPageBuffer.write(line);
        currentPageBuffer.write('\n');
        currentCharsCount += lineLength;
        currentCumulativeOffset += line.length + 1;
      }
    }

    if (currentPageBuffer.isNotEmpty) {
      pages.add(currentPageBuffer.toString());
      _pageStartOffsets.add(currentCumulativeOffset - currentPageBuffer.length);
    }

    return pages.isEmpty ? ['暂无内容'] : pages;
  }

  int _getCharsPerPage(double fontSize) {
    // 基础字号 18 对应的字符数
    const baseFontSize = 18.0;
    // 假设一页显示 15 行，每行 25 字，约 400 字
    const baseCharsPerPage = 450; 
    
    // 字号越大，每页字符越少
    final scaleFactor = (baseFontSize / fontSize) * (baseFontSize / fontSize);
    int count = (baseCharsPerPage * scaleFactor).round();

    return count.clamp(100, 2500);
  }

  // 移除不再需要的 _getPlainText

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });
  }

  void _handleTap(TapDownDetails details) {
    final size = MediaQuery.of(context).size;
    final xPosition = details.globalPosition.dx;
    final screenWidth = size.width;

    // 点击区域修改为横向三等分
    // 左侧1/3区域：上一页
    if (xPosition < screenWidth / 3) {
      _previousPage();
    }
    // 中间1/3区域：显示/隐藏菜单
    else if (xPosition < screenWidth * 2 / 3) {
      _toggleControls();
    }
    // 右侧1/3区域：下一页
    else {
      _nextPage();
    }
  }

  void _previousPage() {
    if (_pageController.hasClients && _pageController.page! > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _nextPage() {
    if (_pageController.hasClients && _pageController.page! < _pages.length - 1) {
      _pageController.nextPage(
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
      isScrollControlled: true,
      builder: (context) => Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return Container(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom + MediaQuery.of(context).padding.bottom,
            ),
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
                  _buildScrollDirectionSelector(themeProvider),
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

  Widget _buildScrollDirectionSelector(ThemeProvider themeProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('滚动方向'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('左右'),
              selected:
                  themeProvider.scrollDirection == ScrollDirection.horizontal,
              onSelected: (selected) {
                if (selected) {
                  themeProvider.setScrollDirection(ScrollDirection.horizontal);
                }
              },
            ),
            ChoiceChip(
              label: const Text('上下'),
              selected:
                  themeProvider.scrollDirection == ScrollDirection.vertical,
              onSelected: (selected) {
                if (selected) {
                  themeProvider.setScrollDirection(ScrollDirection.vertical);
                }
              },
            ),
          ],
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
    if (widget.book.id == null || widget.book.id! < 0) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('示例书籍暂不支持添加书签')));
      }
      return;
    }

    final readingProvider = context.read<ReadingProvider>();

    if (_isBookmarked) {
      final bookmark = readingProvider.bookmarks.firstWhere(
        (b) => b.bookId == widget.book.id && b.pageNumber == _currentPage,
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
      // Find current chapter
      String chapterTitle = widget.book.title;
      for (var chapter in _parsedChapters) {
        if (chapter.pageNumber != null && chapter.pageNumber! <= _currentPage) {
          chapterTitle = chapter.title ?? widget.book.title;
        } else {
          break;
        }
      }

      final bookmark = Bookmark(
        bookId: widget.book.id!,
        chapterId: 1, // We could map this to a real chapter id if needed
        pageNumber: _currentPage,
        title: chapterTitle,
        createdDate: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      );
      try {
        await readingProvider.addBookmark(bookmark);
        setState(() {
          _isBookmarked = true;
        });
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('书签已添加')));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('添加书签失败: $e')));
        }
      }
    }
  }

  Future<void> _loadBookmarks() async {
    if (widget.book.id == null) return;
    final readingProvider = context.read<ReadingProvider>();
    await readingProvider.loadBookmarks(widget.book.id!);
    await readingProvider.loadChapters(widget.book.id!);

    if (mounted) {
      setState(() {
        _isBookmarked = readingProvider.bookmarks.any(
          (b) => b.bookId == widget.book.id && b.pageNumber == _currentPage,
        );
      });
    }
  }

  void _showChapterBottomSheet() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Consumer<ReadingProvider>(
        builder: (context, readingProvider, child) {
          final chapters = _parsedChapters.isNotEmpty ? _parsedChapters : readingProvider.chapters;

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
                            if (_pageController.hasClients) {
                              final targetPage = (chapter.pageNumber?.toInt() ?? 1) - 1;
                              _pageController.animateToPage(
                                targetPage.clamp(0, _totalPages - 1),
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                              );
                            }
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
    final lines = text.split('\n');

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (line.isNotEmpty) {
        spans.add(TextSpan(text: line, style: textStyle));
      }

      if (i < lines.length - 1) {
        // 如果是换行符，添加一个换行。
        // 注意：如果是空行，这里也会添加换行，从而实现段落间距。
        spans.add(const TextSpan(text: '\n'));
      }
    }

    return spans;
  }

  Widget _buildPageViewContent(
    ThemeProvider themeProvider,
    TextStyle textStyle,
  ) {
    return PageView.builder(
      itemCount: _pages.length,
      controller: _pageController,
      scrollDirection: themeProvider.scrollDirection == ScrollDirection.horizontal
          ? Axis.horizontal
          : Axis.vertical,
      itemBuilder: (context, index) {
        return Padding(
          padding: EdgeInsets.only(bottom: themeProvider.verticalMargin),
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: themeProvider.horizontalMargin,
            ),
            child: _buildContentWidget(_pages[index], textStyle),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          // 顶部标题栏（始终显示）
          // _buildTopBar(),

          // 内容区域
          GestureDetector(
            onTapDown: _handleTap,
            onLongPress: _showSettingsBottomSheet,
            child: Consumer<ThemeProvider>(
              builder: (context, themeProvider, child) {
                if (widget.book.fileType.toLowerCase() == 'pdf' && widget.book.id != null && widget.book.id! > 0) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 60),
                    child: SfPdfViewer.file(
                      File(widget.book.filePath),
                      initialPageNumber: widget.initialPage,
                      onPageChanged: (PdfPageChangedDetails details) {
                        setState(() {
                          _currentPage = details.newPageNumber;
                        });
                      },
                    ),
                  );
                }

                final textStyle = TextStyle(
                  fontSize: themeProvider.fontSize,
                  fontFamily: themeProvider.fontFamily,
                  height: themeProvider.lineHeight,
                  letterSpacing: themeProvider.letterSpacing,
                  color: theme.textTheme.bodyLarge?.color,
                );

                return Padding(
                  padding: EdgeInsets.only(
                    left: themeProvider.horizontalMargin,
                    right: themeProvider.horizontalMargin,
                    top: 60, // 为顶部栏留出空间
                  ),
                  child: _buildPageViewContent(themeProvider, textStyle),
                );
              },
            ),
          ),

          // 右下角进度指示器（始终显示）
          _buildProgressIndicator(),

          // 控制面板（点击中间区域时显示）
          if (_showControls) _buildControlsOverlay(),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    final progressPercent = (_readingProgress * 100).toStringAsFixed(0);
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    
    return Positioned(
      bottom: 16 + bottomPadding,
      right: 16,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          '$_currentPage/$_totalPages  $progressPercent%',
          style: const TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
    );
  }

  Widget _buildControlsOverlay() {
    return GestureDetector(
      onTap: _toggleControls, // 点击遮罩层关闭弹窗
      child: Container(
        color: Colors.black.withValues(alpha: 0.3),
        child: GestureDetector(
            onTap: () {}, // 阻止点击弹窗内容时关闭
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  padding: EdgeInsets.only(
                    left: 10,
                    right: 10,
                    top: 10,
                    bottom: MediaQuery.of(context).viewInsets.bottom + MediaQuery.of(context).padding.bottom,
                  ),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildControlButton(
                        icon: Icons.settings,
                        label: '设置',
                        onTap: () {
                          _showControls = false;
                          setState(() {});
                          _showSettingsBottomSheet();
                        },
                      ),
                      _buildControlButton(
                        icon: Icons.list,
                        label: '目录',
                        onTap: _showChapterBottomSheet,
                      ),
                      _buildControlButton(
                        icon: _isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                        label: _isBookmarked ? '取消书签' : '添加书签',
                        onTap: _toggleBookmark,
                      ),
                      // _buildControlButton(
                      //   icon: Icons.arrow_back,
                      //   label: '返回',
                      //   onTap: () => Navigator.pop(context),
                      // ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 28, color: Colors.black87),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    final theme = Theme.of(context);

    return Container(
      height: 60,
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        border: Border(bottom: BorderSide(color: theme.dividerColor, width: 1)),
      ),
      child: Row(
        children: [
          IconButton(
            icon: Icon(
              Icons.arrow_back,
              color: theme.textTheme.bodyLarge?.color,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.book.title,
                  style: TextStyle(
                    color: theme.textTheme.bodyLarge?.color,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                if (widget.book.fileType.isNotEmpty)
                  Text(
                    _getFileTypeName(),
                    style: TextStyle(
                      color: theme.textTheme.bodyMedium?.color?.withOpacity(
                        0.7,
                      ),
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              _isBookmarked ? Icons.bookmark : Icons.bookmark_border,
              color: theme.textTheme.bodyLarge?.color,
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
}
