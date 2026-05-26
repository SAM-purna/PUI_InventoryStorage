import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'constants.dart';

class StorageService {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  // ─── Save ────────────────────────────────────────────
  static Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(key: AppConstants.accessTokenKey,  value: accessToken);
    await _storage.write(key: AppConstants.refreshTokenKey, value: refreshToken);
  }

  static Future<void> saveUserInfo({
    required String name,
    required String email,
    required String role,
  }) async {
    await _storage.write(key: AppConstants.userNameKey,  value: name);
    await _storage.write(key: AppConstants.userEmailKey, value: email);
    await _storage.write(key: AppConstants.userRoleKey,  value: role);
  }

  // ─── Read ─────────────────────────────────────────────
  static Future<String?> getAccessToken()  async =>
      await _storage.read(key: AppConstants.accessTokenKey);

  static Future<String?> getRefreshToken() async =>
      await _storage.read(key: AppConstants.refreshTokenKey);

  static Future<String?> getUserName()  async =>
      await _storage.read(key: AppConstants.userNameKey);

  static Future<String?> getUserEmail() async =>
      await _storage.read(key: AppConstants.userEmailKey);

  static Future<String?> getUserRole()  async =>
      await _storage.read(key: AppConstants.userRoleKey);

  static Future<bool> isLoggedIn() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  // ─── Delete ───────────────────────────────────────────
  static Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}
