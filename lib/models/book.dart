import 'dart:ui';

class Book {
  final int? id;
  final String title;
  final String author;
  final String description;
  final String category;
  final int year;
  final int pageCount;
  final double rating;
  final Color coverColor1;
  final Color coverColor2;
  final String? coverImageUrl;
  final String? content;
  final String? filePath;
  final String status;
  final bool isFavorite;
  final String? createdAt;

  Book({
    this.id,
    required this.title,
    required this.author,
    required this.description,
    required this.category,
    required this.year,
    required this.pageCount,
    this.rating = 0.0,
    this.coverColor1 = const Color(0xFF1A237E),
    this.coverColor2 = const Color(0xFF4A148C),
    this.coverImageUrl,
    this.content,
    this.filePath,
    this.status = 'Belum Dibaca',
    this.isFavorite = false,
    this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'author': author,
        'description': description,
        'category': category,
        'year': year,
        'pageCount': pageCount,
        'rating': rating,
        'coverColor1': coverColor1.toARGB32(),
        'coverColor2': coverColor2.toARGB32(),
        'coverImageUrl': coverImageUrl,
        'content': content,
        'filePath': filePath,
        'status': status,
        'isFavorite': isFavorite ? 1 : 0,
        'createdAt': createdAt,
      };

  factory Book.fromMap(Map<String, dynamic> map) => Book(
        id: map['id'] as int?,
        title: map['title'] as String,
        author: map['author'] as String,
        description: map['description'] as String,
        category: map['category'] as String,
        year: map['year'] as int,
        pageCount: map['pageCount'] as int,
        rating: (map['rating'] as num).toDouble(),
        coverColor1: Color(map['coverColor1'] as int),
        coverColor2: Color(map['coverColor2'] as int),
        coverImageUrl: map['coverImageUrl'] as String?,
        content: map['content'] as String?,
        filePath: map['filePath'] as String?,
        status: map['status'] as String? ?? 'Belum Dibaca',
        isFavorite: (map['isFavorite'] as int?) == 1,
        createdAt: map['createdAt'] as String?,
      );

  Book copyWith({
    int? id,
    String? title,
    String? author,
    String? description,
    String? category,
    int? year,
    int? pageCount,
    double? rating,
    Color? coverColor1,
    Color? coverColor2,
    String? coverImageUrl,
    String? content,
    String? filePath,
    String? status,
    bool? isFavorite,
    String? createdAt,
  }) =>
      Book(
        id: id ?? this.id,
        title: title ?? this.title,
        author: author ?? this.author,
        description: description ?? this.description,
        category: category ?? this.category,
        year: year ?? this.year,
        pageCount: pageCount ?? this.pageCount,
        rating: rating ?? this.rating,
        coverColor1: coverColor1 ?? this.coverColor1,
        coverColor2: coverColor2 ?? this.coverColor2,
        coverImageUrl: coverImageUrl ?? this.coverImageUrl,
        content: content ?? this.content,
        filePath: filePath ?? this.filePath,
        status: status ?? this.status,
        isFavorite: isFavorite ?? this.isFavorite,
        createdAt: createdAt ?? this.createdAt,
      );
}
