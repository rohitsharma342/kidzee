import 'package:flutter/material.dart';
import '../data/models/comic_model.dart';
import '../data/static_data.dart';

class ComicController extends ChangeNotifier {
  List<ComicModel> _allComics = [];
  List<ComicModel> _filteredComics = [];
  String _selectedCategory = 'All';
  String _searchQuery = '';
  bool _isLoading = false;
  int _currentPage = 0;
  double _zoomLevel = 1.0;
  Map<String, int> _bookmarkedPages = {};

  List<ComicModel> get allComics => _allComics;
  List<ComicModel> get filteredComics => _filteredComics;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  int get currentPage => _currentPage;
  double get zoomLevel => _zoomLevel;
  Map<String, int> get bookmarkedPages => _bookmarkedPages;

  List<ComicModel> get trendingComics => _allComics.where((c) => c.isTrending).toList();
  List<ComicModel> get recommendedComics => _allComics.where((c) => c.isRecommended).toList();
  List<String> get categories => StaticData.categories;

  ComicController() {
    loadComics();
  }

  Future<void> loadComics() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    _allComics = StaticData.comics;
    _filteredComics = _allComics;
    _isLoading = false;
    notifyListeners();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
  }

  void setSearchQuery(String query) {
    _searchQuery = query.trim();
    _applyFilters();
  }

  void _applyFilters() {
    _filteredComics = _allComics.where((comic) {
      final matchesCategory = _selectedCategory == 'All' || comic.category == _selectedCategory;
      final matchesSearch = _searchQuery.isEmpty ||
          comic.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          comic.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          comic.author.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
    notifyListeners();
  }

  void setCurrentPage(int page) {
    _currentPage = page;
    notifyListeners();
  }

  void nextPage(int totalPages) {
    if (_currentPage < totalPages - 1) {
      _currentPage++;
      notifyListeners();
    }
  }

  void previousPage() {
    if (_currentPage > 0) {
      _currentPage--;
      notifyListeners();
    }
  }

  void setZoomLevel(double level) {
    _zoomLevel = level.clamp(0.5, 3.0);
    notifyListeners();
  }

  void zoomIn() {
    setZoomLevel(_zoomLevel + 0.25);
  }

  void zoomOut() {
    setZoomLevel(_zoomLevel - 0.25);
  }

  void resetZoom() {
    _zoomLevel = 1.0;
    notifyListeners();
  }

  void resetReader() {
    _currentPage = 0;
    _zoomLevel = 1.0;
    notifyListeners();
  }

  void bookmarkPage(String comicId, int page) {
    _bookmarkedPages[comicId] = page;
    notifyListeners();
  }

  void removeBookmark(String comicId) {
    _bookmarkedPages.remove(comicId);
    notifyListeners();
  }

  bool isPageBookmarked(String comicId, int page) {
    return _bookmarkedPages[comicId] == page;
  }

  int? getBookmarkedPage(String comicId) {
    return _bookmarkedPages[comicId];
  }

  ComicModel? getComicById(String id) {
    try {
      return _allComics.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }

  List<ComicModel> getSavedComics(List<String> savedIds) {
    return _allComics.where((c) => savedIds.contains(c.id)).toList();
  }
}