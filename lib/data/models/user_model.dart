class UserModel {
  final String id;
  final String name;
  final String email;
  final String avatarUrl;
  final bool isParent;
  final bool parentalControlEnabled;
  final List<String> savedComicIds;
  final List<String> bookmarkedPages;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.avatarUrl,
    this.isParent = false,
    this.parentalControlEnabled = true,
    this.savedComicIds = const [],
    this.bookmarkedPages = const [],
    required this.createdAt,
  });

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? avatarUrl,
    bool? isParent,
    bool? parentalControlEnabled,
    List<String>? savedComicIds,
    List<String>? bookmarkedPages,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isParent: isParent ?? this.isParent,
      parentalControlEnabled: parentalControlEnabled ?? this.parentalControlEnabled,
      savedComicIds: savedComicIds ?? this.savedComicIds,
      bookmarkedPages: bookmarkedPages ?? this.bookmarkedPages,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}