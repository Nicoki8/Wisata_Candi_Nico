import 'package:flutter/foundation.dart';

class AuthProvider extends ChangeNotifier {
  bool _isSignedIn = false;
  String _username = '';
  String _fullName = '';

  bool get isSignedIn => _isSignedIn;
  String get username => _username;
  String get fullName => _fullName;

  void signIn(String username, {String fullName = ''}) {
    _isSignedIn = true;
    _username = username;
    _fullName = fullName;
    notifyListeners();
  }

  void signOut() {
    _isSignedIn = false;
    _username = '';
    _fullName = '';
    notifyListeners();
  }
}