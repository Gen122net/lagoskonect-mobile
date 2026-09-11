import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StorageService {
  static const String _keyToken = 'jwt_token';
  static const String _keyRefreshToken = 'refresh_token';
  static const String _keyUserId = 'user_id';
  static const String _keyIsAuthenticated = 'is_authenticated';
  static const String _keyOnboardingComplete = 'onboarding_complete';
  static const String _keyHas2faEnabled = 'has_2fa_enabled';
  static const _keySeenOnboarding = 'seen_onboarding';

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  late SharedPreferences _prefs;

  static const _keySeenWelcome = 'seen_welcome';

  bool get hasSeenOnboarding => _prefs.getBool(_keySeenOnboarding) ?? false;

  /// Gate for the post-sign-up onboarding + welcome flow. Mirrors the server's
  /// `hasSeenWelcome` on the user object; refreshed from it on every login.
  bool get hasSeenWelcome => _prefs.getBool(_keySeenWelcome) ?? false;

  bool _initialized = false;
  String? _cachedToken;

  String? get cachedToken => _cachedToken;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _cachedToken = await _secureStorage.read(key: _keyToken);
    _initialized = true;
  }

  void _ensureInitialized() {
    if (!_initialized) {
      throw StateError('StorageService must be initialized before use');
    }
  }

  Future<void> setSeenOnboarding() async {
    await _prefs.setBool(_keySeenOnboarding, true);
  }

  Future<void> setSeenWelcome(bool value) async {
    await _prefs.setBool(_keySeenWelcome, value);
  }

  Future<void> saveToken(String token) async {
    _ensureInitialized();
    _cachedToken = token;
    await _secureStorage.write(key: _keyToken, value: token);
  }

  Future<String?> getToken() async {
    _ensureInitialized();
    return await _secureStorage.read(key: _keyToken);
  }

  Future<void> deleteToken() async {
    _ensureInitialized();
    _cachedToken = null;
    await _secureStorage.delete(key: _keyToken);
  }

  Future<void> saveRefreshToken(String token) async {
    _ensureInitialized();
    await _secureStorage.write(key: _keyRefreshToken, value: token);
  }

  Future<String?> getRefreshToken() async {
    _ensureInitialized();
    return await _secureStorage.read(key: _keyRefreshToken);
  }

  Future<void> deleteRefreshToken() async {
    _ensureInitialized();
    await _secureStorage.delete(key: _keyRefreshToken);
  }

  Future<void> setAuthenticated(bool value) async {
    _ensureInitialized();
    await _prefs.setBool(_keyIsAuthenticated, value);
  }

  bool isAuthenticated() {
    _ensureInitialized();
    return _prefs.getBool(_keyIsAuthenticated) ?? false;
  }

  Future<void> saveUserId(int userId) async {
    _ensureInitialized();
    await _prefs.setInt(_keyUserId, userId);
  }

  int? getUserId() {
    _ensureInitialized();
    return _prefs.getInt(_keyUserId);
  }

  Future<void> deleteUserId() async {
    _ensureInitialized();
    await _prefs.remove(_keyUserId);
  }

  Future<void> setOnboardingComplete(bool value) async {
    _ensureInitialized();
    await _prefs.setBool(_keyOnboardingComplete, value);
  }

  bool isOnboardingComplete() {
    _ensureInitialized();
    return _prefs.getBool(_keyOnboardingComplete) ?? false;
  }

  Future<void> set2faEnabled(bool value) async {
    _ensureInitialized();
    await _prefs.setBool(_keyHas2faEnabled, value);
  }

  bool has2faEnabled() {
    _ensureInitialized();
    return _prefs.getBool(_keyHas2faEnabled) ?? false;
  }

  Future<void> clearAll() async {
    _ensureInitialized();
    _cachedToken = null;
    await _secureStorage.delete(key: _keyToken);
    await _secureStorage.delete(key: _keyRefreshToken);
    await _prefs.remove(_keyUserId);
    await _prefs.setBool(_keyIsAuthenticated, false);
  }

  Future<void> saveString(String key, String value) async {
    _ensureInitialized();
    await _prefs.setString(key, value);
  }

  String? getString(String key) {
    _ensureInitialized();
    return _prefs.getString(key);
  }

  Future<void> saveBool(String key, bool value) async {
    _ensureInitialized();
    await _prefs.setBool(key, value);
  }

  bool? getBool(String key) {
    _ensureInitialized();
    return _prefs.getBool(key);
  }

  Future<void> removeKey(String key) async {
    _ensureInitialized();
    await _prefs.remove(key);
  }
}
