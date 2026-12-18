import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nico_candi/utils/user_storage.dart';

class AuthProvider extends ChangeNotifier {
  bool _isSignedIn = false;
  String _username = '';
  String _fullName = '';
  String _profileImagePath = '';

  bool get isSignedIn => _isSignedIn;
  String get username => _username;
  String get fullName => _fullName;
  String get profileImagePath => _profileImagePath;

  AuthProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final signedIn = prefs.getBool('isSignedIn') ?? false;

    if (signedIn) {
      final user = await UserStorage.loadUser();
      if (user != null) {
        _isSignedIn = true;
        _username = user.username;
        _fullName = user.fullName;
        _profileImagePath = prefs.getString('profile_image_path') ?? '';
      }
    }
    notifyListeners();
  }

  Future<void> signIn(String username, {String fullName = ''}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isSignedIn', true);

    _isSignedIn = true;
    _username = username;
    _fullName = fullName;
    _profileImagePath = prefs.getString('profile_image_path') ?? '';
    notifyListeners();
  }

  Future<void> signOut() async {
    _isSignedIn = false;
    _username = '';
    _fullName = '';
    _profileImagePath = '';
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isSignedIn', false);
    await prefs.remove('profile_image_path');
    await UserStorage.clearUser();
  }

  Future<void> updateFullName(String newName) async {
    final saved = await UserStorage.updateFullName(newName);
    if (saved) {
      _fullName = newName;
      notifyListeners();
    }
  }

  Future<void> setProfileImage(String path) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_image_path', path);
    _profileImagePath = path;
    notifyListeners();
  }
}