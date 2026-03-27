class Highlight {
  final int? id;
  final int bookId;
  final int chapterId;
  final int pageNumber;
  final int startOffset;
  final int endOffset;
  final String text;
  final String color;
  final String? note;
  final int? createdDate;
  final int colorIndex; // 颜色索引 0-4

  Highlight({
    this.id,
    required this.bookId,
    required this.chapterId,
    required this.pageNumber,
    required this.startOffset,
    required this.endOffset,
    required this.text,
    required this.color,
    this.note,
    this.createdDate,
    this.colorIndex = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'book_id': bookId,
      'chapter_id': chapterId,
      'page_number': pageNumber,
      'start_offset': startOffset,
      'end_offset': endOffset,
      'text': text,
      'color': color,
      'note': note,
      'created_date': createdDate,
      'color_index': colorIndex,
    };
  }

  factory Highlight.fromMap(Map<String, dynamic> map) {
    return Highlight(
      id: map['id'],
      bookId: map['book_id'],
      chapterId: map['chapter_id'],
      pageNumber: map['page_number'],
      startOffset: map['start_offset'],
      endOffset: map['end_offset'],
      text: map['text'],
      color: map['color'],
      note: map['note'],
      createdDate: map['created_date'],
      colorIndex: map['color_index'] ?? 0,
    );
  }

  Highlight copyWith({
    int? id,
    int? bookId,
    int? chapterId,
    int? pageNumber,
    int? startOffset,
    int? endOffset,
    String? text,
    String? color,
    String? note,
    int? createdDate,
    int? colorIndex,
  }) {
    return Highlight(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      chapterId: chapterId ?? this.chapterId,
      pageNumber: pageNumber ?? this.pageNumber,
      startOffset: startOffset ?? this.startOffset,
      endOffset: endOffset ?? this.endOffset,
      text: text ?? this.text,
      color: color ?? this.color,
      note: note ?? this.note,
      createdDate: createdDate ?? this.createdDate,
      colorIndex: colorIndex ?? this.colorIndex,
    );
  }
}
