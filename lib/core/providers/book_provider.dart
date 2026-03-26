import 'package:flutter/foundation.dart';
import '../../models/book.dart';
import '../../core/database/database_helper.dart';

class BookProvider with ChangeNotifier {
  List<Book> _books = [];
  List<Book> get books => _books;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  BookProvider() {
    loadBooks();
  }

  Future<void> loadBooks() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final booksData = await DatabaseHelper.instance.query(
        'books',
        orderBy: 'added_date DESC',
      );
      _books = booksData.map((data) => Book.fromMap(data)).toList();
      _isLoading = false;
      _error = null;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> addBook(Book book) async {
    try {
      final id = await DatabaseHelper.instance.insert('books', book.toMap());
      final newBook = book.copyWith(id: id);
      _books.insert(0, newBook);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateBook(Book book) async {
    try {
      await DatabaseHelper.instance.update(
        'books',
        book.toMap(),
        where: 'id = ?',
        whereArgs: [book.id],
      );
      final index = _books.indexWhere((b) => b.id == book.id);
      if (index != -1) {
        _books[index] = book;
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteBook(int bookId) async {
    try {
      await DatabaseHelper.instance.delete(
        'books',
        where: 'id = ?',
        whereArgs: [bookId],
      );
      _books.removeWhere((book) => book.id == bookId);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Book? getBookById(int id) {
    return _books.firstWhere((book) => book.id == id);
  }

  Future<void> updateLastReadDate(int bookId) async {
    try {
      final now = DateTime.now().millisecondsSinceEpoch;
      await DatabaseHelper.instance.update(
        'books',
        {'last_read_date': now},
        where: 'id = ?',
        whereArgs: [bookId],
      );
      await loadBooks();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}
