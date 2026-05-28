import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static const String _keyAuthToken = 'auth_token';
  static const String _keyRefreshToken = 'refresh_token';
  static const String _keyUserId = 'user_id';
  static const String _keyUserEmail = 'user_email';

  static const FlutterSecureStorage _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  // ── Guardar token JWT ─────────────────────────────────────────────
  Future<void> saveAuthToken(String token) async {
    await _storage.write(key: _keyAuthToken, value: token);
  }

  // ── Leer token JWT ────────────────────────────────────────────────
  Future<String?> getAuthToken() async {
    return await _storage.read(key: _keyAuthToken);
  }

  // ── Verificar sesión activa ───────────────────────────────────────
  Future<bool> hasActiveSession() async {
    final token = await getAuthToken();
    return token != null && token.isNotEmpty;
  }

  // ── Borrar TODOS los datos al logout ──────────────────────────────
  Future<void> clearSession() async {
    await Future.wait([
      _storage.delete(key: _keyAuthToken),
      _storage.delete(key: _keyRefreshToken),
      _storage.delete(key: _keyUserId),
      _storage.delete(key: _keyUserEmail),
    ]);
  }
}