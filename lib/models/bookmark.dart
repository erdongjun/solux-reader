class Bookmark {
  final int? id;
  final int bookId;
  final int chapterId;
  final int pageNumber;
  final String? title;
  final String? note;
  final int? createdDate;
  final String? category; // 书签分类
  final int sortOrder; // 排序顺序

  Bookmark({
    this.id,
    required this.bookId,
    required this.chapterId,
    required this.pageNumber,
    this.title,
    this.note,
    this.createdDate,
    this.category,
    this.sortOrder = 0,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'book_id': bookId,
      'chapter_id': chapterId,
      'page_number': pageNumber,
      'title': title,
      'note': note,
      'created_date': createdDate,
      'category': category,
      'sort_order': sortOrder,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  factory Bookmark.fromMap(Map<String, dynamic> map) {
    return Bookmark(
      id: map['id'],
      bookId: map['book_id'] ?? 0,
      chapterId: map['chapter_id'] ?? 0,
      pageNumber: map['page_number'] ?? 1,
      title: map['title'],
      note: map['note'],
      createdDate: map['created_date'],
      category: map['category'],
      sortOrder: map['sort_order'] ?? 0,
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
    String? category,
    int? sortOrder,
  }) {
    return Bookmark(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      chapterId: chapterId ?? this.chapterId,
      pageNumber: pageNumber ?? this.pageNumber,
      title: title ?? this.title,
      note: note ?? this.note,
      createdDate: createdDate ?? this.createdDate,
      category: category ?? this.category,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}
