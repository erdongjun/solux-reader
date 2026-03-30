class Book {
  final int? id;
  final String title;
  final String? author;
  final String filePath;
  final String fileType;
  final String? coverPath;
  final int? totalPages;
  final int? totalChapters;
  final int? fileSize;
  final int? addedDate;
  final int? lastReadDate;
  final String? remark;

  Book({
    this.id,
    required this.title,
    this.author,
    required this.filePath,
    required this.fileType,
    this.coverPath,
    this.totalPages,
    this.totalChapters,
    this.fileSize,
    this.addedDate,
    this.lastReadDate,
    this.remark,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'file_path': filePath,
      'file_type': fileType,
      'cover_path': coverPath,
      'total_pages': totalPages,
      'total_chapters': totalChapters,
      'file_size': fileSize,
      'added_date': addedDate,
      'last_read_date': lastReadDate,
      'remark': remark,
    };
  }

  factory Book.fromMap(Map<String, dynamic> map) {
    return Book(
      id: map['id'],
      title: map['title'],
      author: map['author'],
      filePath: map['file_path'],
      fileType: map['file_type'],
      coverPath: map['cover_path'],
      totalPages: map['total_pages'],
      totalChapters: map['total_chapters'],
      fileSize: map['file_size'],
      addedDate: map['added_date'],
      lastReadDate: map['last_read_date'],
      remark: map['remark'],
    );
  }

  Book copyWith({
    int? id,
    String? title,
    String? author,
    String? filePath,
    String? fileType,
    String? coverPath,
    int? totalPages,
    int? totalChapters,
    int? fileSize,
    int? addedDate,
    int? lastReadDate,
    String? remark,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      filePath: filePath ?? this.filePath,
      fileType: fileType ?? this.fileType,
      coverPath: coverPath ?? this.coverPath,
      totalPages: totalPages ?? this.totalPages,
      totalChapters: totalChapters ?? this.totalChapters,
      fileSize: fileSize ?? this.fileSize,
      addedDate: addedDate ?? this.addedDate,
      lastReadDate: lastReadDate ?? this.lastReadDate,
      remark: remark ?? this.remark,
    );
  }
}
