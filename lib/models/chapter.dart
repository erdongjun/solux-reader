class Chapter {
  final int? id;
  final int bookId;
  final String? title;
  final int? contentOffset;
  final int? contentLength;
  final int? pageNumber;

  Chapter({
    this.id,
    required this.bookId,
    this.title,
    this.contentOffset,
    this.contentLength,
    this.pageNumber,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'book_id': bookId,
      'title': title,
      'content_offset': contentOffset,
      'content_length': contentLength,
      'page_number': pageNumber,
    };
  }

  factory Chapter.fromMap(Map<String, dynamic> map) {
    return Chapter(
      id: map['id'],
      bookId: map['book_id'],
      title: map['title'],
      contentOffset: map['content_offset'],
      contentLength: map['content_length'],
      pageNumber: map['page_number'],
    );
  }

  Chapter copyWith({
    int? id,
    int? bookId,
    String? title,
    int? contentOffset,
    int? contentLength,
    int? pageNumber,
  }) {
    return Chapter(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      title: title ?? this.title,
      contentOffset: contentOffset ?? this.contentOffset,
      contentLength: contentLength ?? this.contentLength,
      pageNumber: pageNumber ?? this.pageNumber,
    );
  }
}
