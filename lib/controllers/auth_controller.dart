import 'package:flutter/material.dart';
import '../data/models/user_model.dart';
import '../data/static_data.dart';

class AuthController extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _error;
  bool _isFirstLaunch = true;
  List<UserModel> _profiles = [];

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isFirstLaunch => _isFirstLaunch;
  bool get isLoggedIn => _currentUser != null;
  List<UserModel> get profiles => _profiles;

  AuthController() {
    _profiles = [StaticData.defaultUser, StaticData.parentUser];
  }

  void setFirstLaunchComplete() {
    _isFirstLaunch = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    if (email.isEmpty || password.isEmpty) {
      _error = 'Please enter both email and password';
      _isLoading = false;
      notifyListeners();
      return false;
    }

    if (!_isValidEmail(email)) {
      _error = 'Please enter a valid email address';
      _isLoading = false;
      notifyListeners();
      return false;
    }

    if (password.length < 6) {
      _error = 'Password must be at least 6 characters';
      _isLoading = false;
      notifyListeners();
      return false;
    }

    _currentUser = StaticData.defaultUser;
    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<bool> signup(String name, String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      _error = 'Please fill in all fields';
      _isLoading = false;
      notifyListeners();
      return false;
    }

    if (!_isValidEmail(email)) {
      _error = 'Please enter a valid email address';
      _isLoading = false;
      notifyListeners();
      return false;
    }

    if (password.length < 6) {
      _error = 'Password must be at least 6 characters';
      _isLoading = false;
      notifyListeners();
      return false;
    }

    _currentUser = UserModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      email: email,
      avatarUrl: 'https://images.unsplash.com/photo-1570295999919-56ceb5ecca61?w=400',
      createdAt: DateTime.now(),
    );
    _isLoading = false;
    notifyListeners();
    return true;
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  void switchProfile(UserModel user) {
    _currentUser = user;
    notifyListeners();
  }

  void updateProfile({
    String? name,
    String? email,
    bool? parentalControlEnabled,
  }) {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(
        name: name,
        email: email,
        parentalControlEnabled: parentalControlEnabled,
      );
      notifyListeners();
    }
  }

  void toggleParentalControl() {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(
        parentalControlEnabled: !_currentUser!.parentalControlEnabled,
      );
      notifyListeners();
    }
  }

  void addSavedComic(String comicId) {
    if (_currentUser != null) {
      final savedIds = List<String>.from(_currentUser!.savedComicIds);
      if (!savedIds.contains(comicId)) {
        savedIds.add(comicId);
        _currentUser = _currentUser!.copyWith(savedComicIds: savedIds);
        notifyListeners();
      }
    }
  }

  void removeSavedComic(String comicId) {
    if (_currentUser != null) {
      final savedIds = List<String>.from(_currentUser!.savedComicIds);
      savedIds.remove(comicId);
      _currentUser = _currentUser!.copyWith(savedComicIds: savedIds);
      notifyListeners();
    }
  }

  bool isComicSaved(String comicId) {
    return _currentUser?.savedComicIds.contains(comicId) ?? false;
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }
}