class ComicModel {
  final String id;
  final String title;
  final String description;
  final String coverImage;
  final String category;
  final String author;
  final int totalPages;
  final List<String> pages;
  final double rating;
  final int readCount;
  final bool isTrending;
  final bool isRecommended;
  final DateTime createdAt;

  ComicModel({
    required this.id,
    required this.title,
    required this.description,
    required this.coverImage,
    required this.category,
    required this.author,
    required this.totalPages,
    required this.pages,
    required this.rating,
    required this.readCount,
    this.isTrending = false,
    this.isRecommended = false,
    required this.createdAt,
  });

  ComicModel copyWith({
    String? id,
    String? title,
    String? description,
    String? coverImage,
    String? category,
    String? author,
    int? totalPages,
    List<String>? pages,
    double? rating,
    int? readCount,
    bool? isTrending,
    bool? isRecommended,
    DateTime? createdAt,
  }) {
    return ComicModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      coverImage: coverImage ?? this.coverImage,
      category: category ?? this.category,
      author: author ?? this.author,
      totalPages: totalPages ?? this.totalPages,
      pages: pages ?? this.pages,
      rating: rating ?? this.rating,
      readCount: readCount ?? this.readCount,
      isTrending: isTrending ?? this.isTrending,
      isRecommended: isRecommended ?? this.isRecommended,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}