import 'package:flutter_test/flutter_test.dart';
import 'package:reader/models/book.dart';

void main() {
  group('Book Model Tests', () {
    test('Book should create with required fields', () {
      final book = Book(
        id: 1,
        title: 'Test Book',
        filePath: '/test/path.txt',
        fileType: 'txt',
      );

      expect(book.id, 1);
      expect(book.title, 'Test Book');
      expect(book.filePath, '/test/path.txt');
      expect(book.fileType, 'txt');
    });

    test('Book toMap should return correct map', () {
      final book = Book(
        id: 1,
        title: 'Test Book',
        author: 'Test Author',
        filePath: '/test/path.txt',
        fileType: 'txt',
        totalPages: 100,
        totalChapters: 10,
      );

      final map = book.toMap();

      expect(map['id'], 1);
      expect(map['title'], 'Test Book');
      expect(map['author'], 'Test Author');
      expect(map['file_path'], '/test/path.txt');
      expect(map['file_type'], 'txt');
      expect(map['total_pages'], 100);
      expect(map['total_chapters'], 10);
    });

    test('Book fromMap should create correct Book', () {
      final map = {
        'id': 1,
        'title': 'Test Book',
        'author': 'Test Author',
        'file_path': '/test/path.txt',
        'file_type': 'txt',
        'total_pages': 100,
      };

      final book = Book.fromMap(map);

      expect(book.id, 1);
      expect(book.title, 'Test Book');
      expect(book.author, 'Test Author');
      expect(book.filePath, '/test/path.txt');
      expect(book.fileType, 'txt');
      expect(book.totalPages, 100);
    });

    test('Book copyWith should update only specified fields', () {
      final book = Book(
        id: 1,
        title: 'Original Title',
        filePath: '/test/path.txt',
        fileType: 'txt',
      );

      final updatedBook = book.copyWith(
        title: 'Updated Title',
        author: 'New Author',
      );

      expect(updatedBook.id, 1);
      expect(updatedBook.title, 'Updated Title');
      expect(updatedBook.author, 'New Author');
      expect(updatedBook.filePath, '/test/path.txt');
      expect(updatedBook.fileType, 'txt');
    });
  });
}
