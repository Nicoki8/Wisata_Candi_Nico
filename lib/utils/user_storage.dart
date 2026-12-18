import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:shared_preferences/shared_preferences.dart';

class UserData {
  final String fullName;
  final String username;
  final String password;

  const UserData({
    required this.fullName,
    required this.username,
    required this.password,
  });
}

class UserStorage {
  static const String _kFullName = 'fullname';
  static const String _kUsername = 'username';
  static const String _kPassword = 'password';
  static const String _kKey = 'key';
  static const String _kIv = 'iv';

  static Future<void> saveUser({
    required String fullName,
    required String username,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final key = encrypt.Key.fromLength(32);
    final iv = encrypt.IV.fromLength(16);
    final encrypter = encrypt.Encrypter(encrypt.AES(key));

    final encryptedName = encrypter.encrypt(fullName, iv: iv);
    final encryptedUsername = encrypter.encrypt(username, iv: iv);
    final encryptedPassword = encrypter.encrypt(password, iv: iv);

    // simpan data pengguna di SharedPreferences
    await prefs.setString(_kFullName, encryptedName.base64);
    await prefs.setString(_kUsername, encryptedUsername.base64);
    await prefs.setString(_kPassword, encryptedPassword.base64);
    await prefs.setString(_kKey, key.base64);
    await prefs.setString(_kIv, iv.base64);
  }

  static Future<UserData?> loadUser() async {
    final prefs = await SharedPreferences.getInstance();

    final encryptedName = prefs.getString(_kFullName) ?? '';
    final encryptedUsername = prefs.getString(_kUsername) ?? '';
    final encryptedPassword = prefs.getString(_kPassword) ?? '';
    final keyString = prefs.getString(_kKey) ?? '';
    final ivString = prefs.getString(_kIv) ?? '';

    if (encryptedName.isEmpty ||
        encryptedUsername.isEmpty ||
        encryptedPassword.isEmpty ||
        keyString.isEmpty ||
        ivString.isEmpty) {
      return null;
    }

    try {
      final key = encrypt.Key.fromBase64(keyString);
      final iv = encrypt.IV.fromBase64(ivString);
      final encrypter = encrypt.Encrypter(encrypt.AES(key));

      return UserData(
        fullName: encrypter.decrypt64(encryptedName, iv: iv),
        username: encrypter.decrypt64(encryptedUsername, iv: iv),
        password: encrypter.decrypt64(encryptedPassword, iv: iv),
      );
    } catch (e) {
      return null;
    }
  }

  static Future<bool> updateFullName(String newName) async {
    final prefs = await SharedPreferences.getInstance();
    final keyString = prefs.getString(_kKey) ?? '';
    final ivString = prefs.getString(_kIv) ?? '';
    if (keyString.isEmpty || ivString.isEmpty) return false;

    final key = encrypt.Key.fromBase64(keyString);
    final iv = encrypt.IV.fromBase64(ivString);
    final encrypter = encrypt.Encrypter(encrypt.AES(key));

    await prefs.setString(_kFullName, encrypter.encrypt(newName, iv: iv).base64);
    return true;
  }

  static Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kFullName, '');
    await prefs.setString(_kUsername, '');
    await prefs.setString(_kPassword, '');
  }
}