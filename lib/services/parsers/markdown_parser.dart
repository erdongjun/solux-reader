import 'dart:io';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../../models/chapter.dart';

class MarkdownParser {
  static Future<Map<String, dynamic>> parseBook(String filePath) async {
    final file = File(filePath);
    final content = await file.readAsString();
    final fileSize = await file.length();

    final title = _extractTitle(file, content);
    final author = _extractAuthor(content);
    final chapters = _parseChapters(content);
    final totalPages = _calculateTotalPages(content);

    return {
      'title': title,
      'author': author,
      'totalPages': totalPages,
      'totalChapters': chapters.length,
      'fileSize': fileSize,
      'chapters': chapters,
      'content': content,
    };
  }

  static String _extractTitle(File file, String content) {
    final lines = content.split('\n');
    for (var line in lines) {
      final trimmed = line.trim();
      if (trimmed.startsWith('# ')) {
        return trimmed.substring(2);
      }
    }
    final fileName = file.uri.pathSegments.last;
    return fileName.replaceAll('.md', '');
  }

  static String? _extractAuthor(String content) {
    final lines = content.split('\n');
    for (var line in lines) {
      final trimmed = line.trim();
      if (trimmed.startsWith('**作者:**') || trimmed.startsWith('**Author:**')) {
        return trimmed.replaceFirst(RegExp(r'^\*\*(作者:|Author:)\*\*\s*'), '');
      }
    }
    return null;
  }

  static List<Chapter> _parseChapters(String content) {
    final chapters = <Chapter>[];
    final chapterPattern = RegExp(r'^#+\s+', multiLine: true);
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
    final wordsPerPage = 400;
    final plainText = content.replaceAll(RegExp(r'[#*`\-\[\]\(\)<>]'), ' ');
    final totalWords = plainText
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .length;
    return (totalWords / wordsPerPage).ceil();
  }

  static List<String> getPages(String content, {int wordsPerPage = 400}) {
    final pages = <String>[];
    final plainText = content.replaceAll(RegExp(r'[#*`\-\[\]\(\)<>]'), ' ');
    final words = plainText
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();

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
