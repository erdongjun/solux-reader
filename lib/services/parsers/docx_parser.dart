import 'dart:io';
import '../../models/chapter.dart';

class DocxParser {
  static Future<Map<String, dynamic>> parseBook(String filePath) async {
    final file = File(filePath);
    final fileSize = await file.length();
    final content = await _extractText(file);

    final title = _extractTitle(file, content);
    final chapters = _parseChapters(content);
    final totalPages = _calculateTotalPages(content);

    return {
      'title': title,
      'author': null,
      'totalPages': totalPages,
      'totalChapters': chapters.length,
      'fileSize': fileSize,
      'chapters': chapters,
      'content': content,
    };
  }

  static Future<String> _extractText(File file) async {
    final bytes = await file.readAsBytes();
    final content = String.fromCharCodes(bytes);

    final cleanContent = content
        .replaceAll(RegExp(r'[^\x20-\x7E\n\r\t]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    return cleanContent;
  }

  static String _extractTitle(File file, String content) {
    final lines = content.split('\n');
    if (lines.isNotEmpty && lines[0].trim().isNotEmpty) {
      return lines[0].trim();
    }
    final fileName = file.uri.pathSegments.last;
    return fileName.replaceAll('.docx', '');
  }

  static List<Chapter> _parseChapters(String content) {
    final chapters = <Chapter>[];
    final chapterPattern = RegExp(
      r'^(Chapter|第[一二三四五六七八九十百千万\d]+[章节篇])',
      multiLine: true,
    );
    final matches = chapterPattern.allMatches(content).toList();

    if (matches.isEmpty) {
      chapters.add(
        Chapter(
          bookId: 0,
          title: '全文',
          contentOffset: 0,
          contentLength: content.length,
          pageNumber: 1,
        ),
      );
      return chapters;
    }

    for (var i = 0; i < matches.length; i++) {
      final match = matches[i];
      final start = match.start;
      final end = i < matches.length - 1
          ? matches[i + 1].start
          : content.length;
      final title = content
          .substring(start, start + match.group(0)!.length)
          .trim();

      chapters.add(
        Chapter(
          bookId: 0,
          title: title,
          contentOffset: start,
          contentLength: end - start,
          pageNumber: i + 1,
        ),
      );
    }

    return chapters;
  }

  static int _calculateTotalPages(String content) {
    final wordsPerPage = 500;
    final totalWords = content.split(RegExp(r'\s+')).length;
    return (totalWords / wordsPerPage).ceil();
  }

  static List<String> getPages(String content, {int wordsPerPage = 500}) {
    final pages = <String>[];
    final words = content.split(RegExp(r'\s+'));

    for (var i = 0; i < words.length; i += wordsPerPage) {
      final end = (i + wordsPerPage < words.length)
          ? i + wordsPerPage
          : words.length;
      final pageContent = words.sublist(i, end).join(' ');
      pages.add(pageContent);
    }

    return pages;
  }
}
