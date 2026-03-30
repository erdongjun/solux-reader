import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import '../../core/providers/book_provider.dart';
import '../../core/providers/app_provider.dart';
import '../../core/providers/reading_provider.dart';
import '../../models/book.dart';
import '../../services/parsers/pdf_parser.dart';
import '../../services/parsers/txt_parser.dart';
import '../../services/parsers/markdown_parser.dart';
import '../../services/parsers/docx_parser.dart';
import 'reading_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  bool _isImporting = false;

  @override
  void initState() {
    super.initState();
    // Load all bookmarks on startup for the bookmarks tab
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReadingProvider>().loadAllBookmarks();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          body: _buildBody(context),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) {
              setState(() {
                _selectedIndex = index;
              });
              if (index == 1) {
                context.read<ReadingProvider>().loadAllBookmarks();
              }
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: '书架',
              ),
              NavigationDestination(
                icon: Icon(Icons.bookmark_outline),
                selectedIcon: Icon(Icons.bookmark),
                label: '书签',
              ),
              NavigationDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings),
                label: '设置',
              ),
            ],
          ),
          floatingActionButton: _selectedIndex == 0
              ? FloatingActionButton(
                  onPressed: () => _showImportDialog(context),
                  child: const Icon(Icons.add),
                )
              : null,
        ),
        if (_isImporting)
          Container(
            color: Colors.black.withOpacity(0.3),
            child: const Center(
              child: Card(
                child: Padding(
                  padding: EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('正在导入书籍...', style: TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildBody(BuildContext context) {
    switch (_selectedIndex) {
      case 0:
        return _buildBookshelf(context);
      case 1:
        return _buildBookmarksTab(context);
      case 2:
        return const SettingsScreen();
      default:
        return _buildBookshelf(context);
    }
  }

  Widget _buildBookmarksTab(BuildContext context) {
    final readingProvider = context.watch<ReadingProvider>();
    final bookProvider = context.watch<BookProvider>();
    final bookmarks = readingProvider.bookmarks;

    if (readingProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (bookmarks.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bookmark_outline, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text('暂无书签', style: TextStyle(color: Colors.grey, fontSize: 18)),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: bookmarks.length,
      itemBuilder: (context, index) {
        final bookmark = bookmarks[index];
        final book = bookProvider.books.firstWhere(
          (b) => b.id == bookmark.bookId,
          orElse: () => Book(title: '未知书籍', filePath: '', fileType: ''),
        );

        return ListTile(
          leading: const Icon(Icons.bookmark, color: Colors.blue),
          title: Text(bookmark.title ?? '无标题'),
          subtitle: Text('《${book.remark ?? book.title}》 - 第 ${bookmark.pageNumber} 页'),
          onTap: () async {
            if (book.filePath.isEmpty) return;

            final appProvider = context.read<AppProvider>();
            String content = '';
            try {
              if (book.fileType.toLowerCase() == 'pdf') {
                content = '';
              } else {
                final file = File(book.filePath);
                if (await file.exists()) {
                  content = await file.readAsString();
                }
              }

              if (!mounted) return;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ReadingScreen(
                    book: book,
                    content: content,
                    initialPage: bookmark.pageNumber ?? 1,
                  ),
                ),
              );
            } catch (e) {
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('跳转失败: $e')),
              );
            }
          },
        );
      },
    );
  }

  Widget _buildBookshelf(BuildContext context) {
    final bookProvider = context.watch<BookProvider>();
    final appProvider = context.watch<AppProvider>();
    final allBooks = [...appProvider.demoBooks, ...bookProvider.books];

    if (bookProvider.isLoading) {
      return SafeArea(child: const Center(child: CircularProgressIndicator()));
    }

    if (allBooks.isEmpty) {
      return SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.menu_book_outlined, size: 80, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text(
                '暂无书籍',
                style: TextStyle(fontSize: 18, color: Colors.grey[600]),
              ),
              const SizedBox(height: 8),
              Text(
                '点击 + 号导入书籍',
                style: TextStyle(fontSize: 14, color: Colors.grey[400]),
              ),
            ],
          ),
        ),
      );
    }

    return SafeArea(
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          childAspectRatio: 0.65,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: allBooks.length,
        itemBuilder: (context, index) {
          final book = allBooks[index];
          return _buildBookCard(book);
        },
      ),
    );
  }

  Widget _buildBookCard(Book book) {
    final appProvider = context.watch<AppProvider>();
    final bookProvider = context.read<BookProvider>();

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: InkWell(
        onLongPress: () => _showBookOptionsDialog(context, book, bookProvider),
        onTap: () async {
          if (!appProvider.isInitialized) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('应用正在初始化，请稍候...')));
            return;
          }

          String content = '暂无内容';
          if (book.id != null && book.id! < 0) {
            // Demo book
            content = appProvider.getDemoContent(book.id!) ?? '暂无内容';
          } else {
            // Local book
            try {
              final file = File(book.filePath);
              if (!await file.exists()) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('文件不存在，可能已被移动或删除')),
                );
                return;
              }

              if (book.fileType.toLowerCase() == 'pdf') {
                content = ''; // PDF content handled via SfPdfViewer.file
              } else {
                content = await file.readAsString();
              }
            } catch (e) {
              content = '读取文件失败: $e';
            }
          }

          if (!mounted) return;

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ReadingScreen(book: book, content: content),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.blue[100],
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(8),
                  ),
                ),
                child: Center(
                  child: Icon(
                    Icons.menu_book,
                    size: 64,
                    color: Colors.blue[300],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
              child: Text(
                book.remark ?? book.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showBookOptionsDialog(BuildContext context, Book book, BookProvider bookProvider) async {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('编辑备注'),
              onTap: () {
                Navigator.pop(context);
                _showEditRemarkDialog(context, book, bookProvider);
              },
            ),
            if (book.id != null && book.id! > 0)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('删除书籍', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  _showDeleteConfirmDialog(context, book, bookProvider);
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditRemarkDialog(BuildContext context, Book book, BookProvider bookProvider) async {
    final controller = TextEditingController(text: book.remark ?? book.title);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('编辑备注'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: '请输入书名备注',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('保存'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final updatedBook = book.copyWith(remark: controller.text);
      await bookProvider.updateBook(updatedBook);
    }
  }

  Color _getFileTypeColor(String fileType) {
    switch (fileType.toLowerCase()) {
      case 'md':
        return Colors.blue;
      case 'txt':
        return Colors.green;
      case 'pdf':
        return Colors.red;
      case 'docx':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  void _showImportDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: 20 + MediaQuery.of(context).padding.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '导入书籍',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf),
              title: const Text('导入 PDF'),
              onTap: () {
                Navigator.pop(context);
                _importFile(['pdf']);
              },
            ),
            ListTile(
              leading: const Icon(Icons.text_snippet),
              title: const Text('导入 TXT'),
              onTap: () {
                Navigator.pop(context);
                _importFile(['txt']);
              },
            ),
            ListTile(
              leading: const Icon(Icons.code),
              title: const Text('导入 Markdown'),
              onTap: () {
                Navigator.pop(context);
                _importFile(['md']);
              },
            ),
            ListTile(
              leading: const Icon(Icons.description),
              title: const Text('导入 Word (Docx)'),
              onTap: () {
                Navigator.pop(context);
                _importFile(['docx']);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showDeleteConfirmDialog(BuildContext context, Book book, BookProvider bookProvider) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要从书架删除《${book.title}》吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('删除'),
          ),
        ],
      ),
    );

    if (confirmed == true && book.id != null) {
      await bookProvider.deleteBook(book.id!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已删除《${book.title}》')),
      );
    }
  }

  Future<void> _importFile(List<String> allowedExtensions) async {
    setState(() => _isImporting = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: allowedExtensions,
      );

      if (result != null && result.files.single.path != null) {
        final path = result.files.single.path!;
        final extension = allowedExtensions.first;

        final bookProvider = Provider.of<BookProvider>(context, listen: false);
        final isDuplicate = bookProvider.books.any((b) => b.filePath == path);
        if (isDuplicate) {
          throw Exception('该书籍已在书架中');
        }

        Map<String, dynamic> bookData;
        switch (extension) {
          case 'pdf':
            bookData = await PdfParser.parseBook(path);
            break;
          case 'txt':
            bookData = await TxtParser.parseBook(path);
            break;
          case 'md':
            bookData = await MarkdownParser.parseBook(path);
            break;
          case 'docx':
            bookData = await DocxParser.parseBook(path);
            break;
          default:
            throw Exception('不支持的文件类型');
        }

        if (!mounted) return;

        final book = Book(
          title: bookData['title'],
          author: bookData['author'],
          filePath: path,
          fileType: extension,
          totalPages: bookData['totalPages'],
          totalChapters: bookData['totalChapters'],
          fileSize: bookData['fileSize'],
          addedDate: DateTime.now().millisecondsSinceEpoch,
        );

        await bookProvider.addBook(book);

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('已导入: ${book.title}')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('导入失败: ${e.toString().replaceFirst('Exception: ', '')}')),
      );
    } finally {
      if (mounted) {
        setState(() => _isImporting = false);
      }
    }
  }
}
