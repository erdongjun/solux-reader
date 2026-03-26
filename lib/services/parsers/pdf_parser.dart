import 'dart:io';
import 'dart:typed_data';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import '../../models/chapter.dart';

class PdfParser {
  static Future<Map<String, dynamic>> parseBook(String filePath) async {
    final file = File(filePath);
    final fileSize = await file.length();

    try {
      final bytes = await file.readAsBytes();
      final pdfDocument = PdfDocument(inputBytes: bytes);
      final totalPages = pdfDocument.pages.count;

      final title = _extractTitle(file);
      final chapters = _parseChapters(totalPages);

      return {
        'title': title,
        'author': null,
        'totalPages': totalPages,
        'totalChapters': chapters.length,
        'fileSize': fileSize,
        'chapters': chapters,
      };
    } catch (e) {
      return {
        'title': _extractTitle(file),
        'author': null,
        'totalPages': 1,
        'totalChapters': 1,
        'fileSize': fileSize,
        'chapters': [
          Chapter(
            bookId: 0,
            title: 'Chapter 1',
            contentOffset: 0,
            contentLength: 1,
            pageNumber: 1,
          ),
        ],
      };
    }
  }

  static String _extractTitle(File file) {
    final fileName = file.uri.pathSegments.last;
    return fileName.replaceAll('.pdf', '');
  }

  static List<Chapter> _parseChapters(int totalPages) {
    final chapters = <Chapter>[];
    final chaptersPerPage = 10;
    final totalChapters = (totalPages / chaptersPerPage).ceil();

    for (var i = 0; i < totalChapters; i++) {
      final startPage = i * chaptersPerPage + 1;
      final endPage = ((i + 1) * chaptersPerPage).clamp(1, totalPages).toInt();

      chapters.add(
        Chapter(
          bookId: 0,
          title: 'Chapter ${i + 1}',
          contentOffset: startPage - 1,
          contentLength: endPage - startPage + 1,
          pageNumber: startPage,
        ),
      );
    }

    return chapters;
  }
}
