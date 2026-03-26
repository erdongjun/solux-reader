class Bookmark {
  final int? id;
  final int bookId;
  final int chapterId;
  final int pageNumber;
  final String? title;
  final String? note;
  final int? createdDate;

  Bookmark({
    this.id,
    required this.bookId,
    required this.chapterId,
    required this.pageNumber,
    this.title,
    this.note,
    this.createdDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'book_id': bookId,
      'chapter_id': chapterId,
      'page_number': pageNumber,
      'title': title,
      'note': note,
      'created_date': createdDate,
    };
  }

  factory Bookmark.fromMap(Map<String, dynamic> map) {
    return Bookmark(
      id: map['id'],
      bookId: map['book_id'],
      chapterId: map['chapter_id'],
      pageNumber: map['page_number'],
      title: map['title'],
      note: map['note'],
      createdDate: map['created_date'],
    );
  }

  Bookmark copyWith({
    int? id,
    int? bookId,
    int? chapterId,
    int? pageNumber,
    String? title,
    String? note,
    int? createdDate,
  }) {
    return Bookmark(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      chapterId: chapterId ?? this.chapterId,
      pageNumber: pageNumber ?? this.pageNumber,
      title: title ?? this.title,
      note: note ?? this.note,
      createdDate: createdDate ?? this.createdDate,
    );
  }
}
