class ReadingProgress {
  final int? id;
  final int bookId;
  final int chapterId;
  final int pageNumber;
  final double scrollPosition;
  final int? lastReadDate;

  ReadingProgress({
    this.id,
    required this.bookId,
    required this.chapterId,
    required this.pageNumber,
    required this.scrollPosition,
    this.lastReadDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'book_id': bookId,
      'chapter_id': chapterId,
      'page_number': pageNumber,
      'scroll_position': scrollPosition,
      'last_read_date': lastReadDate,
    };
  }

  factory ReadingProgress.fromMap(Map<String, dynamic> map) {
    return ReadingProgress(
      id: map['id'],
      bookId: map['book_id'],
      chapterId: map['chapter_id'],
      pageNumber: map['page_number'],
      scrollPosition: map['scroll_position'],
      lastReadDate: map['last_read_date'],
    );
  }

  ReadingProgress copyWith({
    int? id,
    int? bookId,
    int? chapterId,
    int? pageNumber,
    double? scrollPosition,
    int? lastReadDate,
  }) {
    return ReadingProgress(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      chapterId: chapterId ?? this.chapterId,
      pageNumber: pageNumber ?? this.pageNumber,
      scrollPosition: scrollPosition ?? this.scrollPosition,
      lastReadDate: lastReadDate ?? this.lastReadDate,
    );
  }
}
