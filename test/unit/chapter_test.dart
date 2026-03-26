import 'package:flutter_test/flutter_test.dart';
import 'package:reader/models/chapter.dart';

void main() {
  group('Chapter Model Tests', () {
    test('Chapter should create with required fields', () {
      final chapter = Chapter(
        id: 1,
        bookId: 1,
        title: 'Test Chapter',
        pageNumber: 1,
      );

      expect(chapter.id, 1);
      expect(chapter.bookId, 1);
      expect(chapter.title, 'Test Chapter');
      expect(chapter.pageNumber, 1);
    });

    test('Chapter toMap should return correct map', () {
      final chapter = Chapter(
        id: 1,
        bookId: 1,
        title: 'Test Chapter',
        contentOffset: 100,
        contentLength: 200,
        pageNumber: 1,
      );

      final map = chapter.toMap();

      expect(map['id'], 1);
      expect(map['book_id'], 1);
      expect(map['title'], 'Test Chapter');
      expect(map['content_offset'], 100);
      expect(map['content_length'], 200);
      expect(map['page_number'], 1);
    });

    test('Chapter fromMap should create correct Chapter', () {
      final map = {
        'id': 1,
        'book_id': 1,
        'title': 'Test Chapter',
        'content_offset': 100,
        'content_length': 200,
        'page_number': 1,
      };

      final chapter = Chapter.fromMap(map);

      expect(chapter.id, 1);
      expect(chapter.bookId, 1);
      expect(chapter.title, 'Test Chapter');
      expect(chapter.contentOffset, 100);
      expect(chapter.contentLength, 200);
      expect(chapter.pageNumber, 1);
    });
  });
}
