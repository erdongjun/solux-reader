import 'package:flutter/foundation.dart';
import '../../models/reading_progress.dart';
import '../../models/bookmark.dart';
import '../../models/highlight.dart';
import '../../models/chapter.dart';
import '../../core/database/database_helper.dart';

class ReadingProvider with ChangeNotifier {
  ReadingProgress? _currentProgress;
  ReadingProgress? get currentProgress => _currentProgress;

  List<Bookmark> _bookmarks = [];
  List<Bookmark> get bookmarks => _bookmarks;

  List<Highlight> _highlights = [];
  List<Highlight> get highlights => _highlights;

  List<Chapter> _chapters = [];
  List<Chapter> get chapters => _chapters;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  Future<void> loadProgress(int bookId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final progressData = await DatabaseHelper.instance.query(
        'reading_progress',
        where: 'book_id = ?',
        whereArgs: [bookId],
      );

      if (progressData.isNotEmpty) {
        _currentProgress = ReadingProgress.fromMap(progressData.first);
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> saveProgress(ReadingProgress progress) async {
    try {
      if (_currentProgress?.id != null) {
        await DatabaseHelper.instance.update(
          'reading_progress',
          progress.toMap(),
          where: 'id = ?',
          whereArgs: [_currentProgress!.id],
        );
      } else {
        final id = await DatabaseHelper.instance.insert(
          'reading_progress',
          progress.toMap(),
        );
        _currentProgress = progress.copyWith(id: id);
      }
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadBookmarks(int bookId) async {
    try {
      final bookmarksData = await DatabaseHelper.instance.query(
        'bookmarks',
        where: 'book_id = ?',
        whereArgs: [bookId],
        orderBy: 'created_date DESC',
      );
      _bookmarks = bookmarksData.map((data) => Bookmark.fromMap(data)).toList();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadAllBookmarks() async {
    try {
      final bookmarksData = await DatabaseHelper.instance.query(
        'bookmarks',
        orderBy: 'created_date DESC',
      );
      _bookmarks = bookmarksData.map((data) => Bookmark.fromMap(data)).toList();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> addBookmark(Bookmark bookmark) async {
    try {
      _error = null;
      final id = await DatabaseHelper.instance.insert(
        'bookmarks',
        bookmark.toMap(),
      );
      final newBookmark = bookmark.copyWith(id: id);
      _bookmarks.insert(0, newBookmark);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteBookmark(int bookmarkId) async {
    try {
      await DatabaseHelper.instance.delete(
        'bookmarks',
        where: 'id = ?',
        whereArgs: [bookmarkId],
      );
      _bookmarks.removeWhere((b) => b.id == bookmarkId);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadHighlights(int bookId) async {
    try {
      final highlightsData = await DatabaseHelper.instance.query(
        'highlights',
        where: 'book_id = ?',
        whereArgs: [bookId],
        orderBy: 'created_date DESC',
      );
      _highlights = highlightsData
          .map((data) => Highlight.fromMap(data))
          .toList();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> addHighlight(Highlight highlight) async {
    try {
      final id = await DatabaseHelper.instance.insert(
        'highlights',
        highlight.toMap(),
      );
      final newHighlight = highlight.copyWith(id: id);
      _highlights.insert(0, newHighlight);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteHighlight(int highlightId) async {
    try {
      await DatabaseHelper.instance.delete(
        'highlights',
        where: 'id = ?',
        whereArgs: [highlightId],
      );
      _highlights.removeWhere((h) => h.id == highlightId);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadChapters(int bookId) async {
    try {
      final chaptersData = await DatabaseHelper.instance.query(
        'chapters',
        where: 'book_id = ?',
        whereArgs: [bookId],
        orderBy: 'page_number ASC',
      );
      _chapters = chaptersData.map((data) => Chapter.fromMap(data)).toList();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}
