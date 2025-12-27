import 'dart:convert';
import 'package:get_storage/get_storage.dart';
import '../data/models/user_model.dart';
import 'constants.dart';

class StorageService {
  static final GetStorage _box = GetStorage();

  // Token Management
  static Future<void> saveToken(String token) async {
    await _box.write(AppConstants.tokenKey, token);
  }

  static String? getToken() {
    return _box.read<String>(AppConstants.tokenKey);
  }

  static Future<void> saveRefreshToken(String token) async {
    await _box.write(AppConstants.refreshTokenKey, token);
  }

  static String? getRefreshToken() {
    return _box.read<String>(AppConstants.refreshTokenKey);
  }

  static Future<void> removeTokens() async {
    await _box.remove(AppConstants.tokenKey);
    await _box.remove(AppConstants.refreshTokenKey);
  }

  // User Management
  static Future<void> saveUser(UserModel user) async {
    await _box.write(AppConstants.userKey, jsonEncode(user.toJson()));
  }

  static UserModel? getUser() {
    final userJson = _box.read<String>(AppConstants.userKey);
    if (userJson != null) {
      return UserModel.fromJson(jsonDecode(userJson));
    }
    return null;
  }

  static Future<void> removeUser() async {
    await _box.remove(AppConstants.userKey);
  }

  // Login State
  static Future<void> setLoggedIn(bool value) async {
    await _box.write(AppConstants.isLoggedInKey, value);
  }

  static bool isLoggedIn() {
    return _box.read<bool>(AppConstants.isLoggedInKey) ?? false;
  }

  // Onboarding
  static Future<void> setOnboardingCompleted(bool value) async {
    await _box.write(AppConstants.onboardingKey, value);
  }

  static bool isOnboardingCompleted() {
    return _box.read<bool>(AppConstants.onboardingKey) ?? false;
  }

  // Theme
  static Future<void> saveThemeMode(String mode) async {
    await _box.write(AppConstants.themeKey, mode);
  }

  static String getThemeMode() {
    return _box.read<String>(AppConstants.themeKey) ?? 'light';
  }

  // Language
  static Future<void> saveLanguage(String lang) async {
    await _box.write(AppConstants.languageKey, lang);
  }

  static String getLanguage() {
    return _box.read<String>(AppConstants.languageKey) ?? 'ar';
  }

  // Generic Methods
  static Future<void> write(String key, dynamic value) async {
    await _box.write(key, value);
  }

  static T? read<T>(String key) {
    return _box.read<T>(key);
  }

  static Future<void> remove(String key) async {
    await _box.remove(key);
  }

  // Clear All Data
  static Future<void> clearAll() async {
    await _box.erase();
  }

  // Clear Auth Data
  static Future<void> clearAuthData() async {
    await removeTokens();
    await removeUser();
    await setLoggedIn(false);
  }
}