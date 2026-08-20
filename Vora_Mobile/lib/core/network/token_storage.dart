import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Secure, persistent storage for the JWT and the minimal identity bits
/// needed to restore a session on app launch (spec: "Local Secure Storage:
/// flutter_secure_storage for JWT tokens").
class TokenStorage {
  TokenStorage._();
  static final TokenStorage instance = TokenStorage._();

  final _storage = const FlutterSecureStorage();

  static const _tokenKey = 'vora_auth_token';
  static const _userIdKey = 'vora_user_id';

  Future<void> saveSession({required String token, required int userId}) =>
      Future.wait([
        _storage.write(key: _tokenKey, value: token),
        _storage.write(key: _userIdKey, value: userId.toString()),
      ]);

  Future<String?> readToken() => _storage.read(key: _tokenKey);

  Future<int?> readUserId() async {
    final raw = await _storage.read(key: _userIdKey);
    return raw == null ? null : int.tryParse(raw);
  }

  Future<void> clear() =>
      Future.wait([_storage.delete(key: _tokenKey), _storage.delete(key: _userIdKey)]);
}
