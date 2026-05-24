// ============================================================================
//  core/services/secure_storage_service.dart  (Lab 12)
//
//  Gestiona el almacenamiento seguro del JWT y datos de sesión usando
//  flutter_secure_storage. En Android usa EncryptedSharedPreferences (API 23+).
// ============================================================================

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static const _tokenKey = 'jwt_token';
  static const _userIdKey = 'user_id';
  static const _lastLoginKey = 'last_login_timestamp';

  final FlutterSecureStorage _storage;

  SecureStorageService()
      : _storage = const FlutterSecureStorage(
          aOptions: AndroidOptions(
            encryptedSharedPreferences: true,
          ),
          iOptions: IOSOptions(
            accessibility: KeychainAccessibility.first_unlock,
          ),
        );

  // ── Token JWT ─────────────────────────────────────────────────────────────

  Future<void> saveToken(String token) =>
      _storage.write(key: _tokenKey, value: token);

  Future<String?> getToken() => _storage.read(key: _tokenKey);

  Future<void> deleteToken() => _storage.delete(key: _tokenKey);

  Future<bool> hasToken() async {
    final token = await _storage.read(key: _tokenKey);
    return token != null && token.isNotEmpty;
  }

  // ── Identificador de usuario ──────────────────────────────────────────────

  Future<void> saveUserId(String userId) =>
      _storage.write(key: _userIdKey, value: userId);

  Future<String?> getUserId() => _storage.read(key: _userIdKey);

  // ── Escritura / Lectura genérica ──────────────────────────────────────────

  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  Future<String?> read(String key) => _storage.read(key: key);

  Future<void> delete(String key) => _storage.delete(key: key);

  // ── Timestamp de último inicio de sesión ─────────────────────────────────

  Future<void> saveLastLoginTimestamp() => _storage.write(
        key: _lastLoginKey,
        value: DateTime.now().toIso8601String(),
      );

  Future<String?> getLastLoginTimestamp() =>
      _storage.read(key: _lastLoginKey);

  // ── Limpieza de sesión ────────────────────────────────────────────────────

  Future<void> clearAll() => _storage.deleteAll();
}
