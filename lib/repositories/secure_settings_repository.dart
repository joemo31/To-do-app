import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final secureSettingsRepositoryProvider = Provider<SecureSettingsRepository>(
  (ref) =>
      throw UnimplementedError('SecureSettingsRepository must be provided'),
);

class SecureSettingsRepository {
  SecureSettingsRepository({
    FlutterSecureStorage? storage,
  }) : _storage = storage ?? const FlutterSecureStorage();

  static const _aiApiKey = 'life_os_ai_api_key';
  static const _authEmail = 'life_os_auth_email';
  static const _authDisplayName = 'life_os_auth_display_name';
  static const _authPasswordHash = 'life_os_auth_password_hash';
  static const _authSignedIn = 'life_os_auth_signed_in';

  final FlutterSecureStorage _storage;

  Future<String?> readAiApiKey() {
    return _storage.read(key: _aiApiKey);
  }

  Future<void> saveAiApiKey(String value) {
    return _storage.write(key: _aiApiKey, value: value);
  }

  Future<void> clearAiApiKey() {
    return _storage.delete(key: _aiApiKey);
  }

  Future<LocalAuthAccount?> readLocalAuthAccount() async {
    final email = await _storage.read(key: _authEmail);
    final displayName = await _storage.read(key: _authDisplayName);
    final passwordHash = await _storage.read(key: _authPasswordHash);
    final signedIn = await _storage.read(key: _authSignedIn);

    if (email == null || displayName == null || passwordHash == null) {
      return null;
    }

    return LocalAuthAccount(
      email: email,
      displayName: displayName,
      passwordHash: passwordHash,
      signedIn: signedIn == 'true',
    );
  }

  Future<LocalAuthSession?> readLocalAuthSession() async {
    final account = await readLocalAuthAccount();
    if (account == null) return null;
    return LocalAuthSession(
      email: account.email,
      displayName: account.displayName,
      signedIn: account.signedIn,
    );
  }

  Future<void> saveLocalAuthAccount({
    required String email,
    required String displayName,
    required String passwordHash,
    required bool signedIn,
  }) async {
    await Future.wait([
      _storage.write(key: _authEmail, value: email),
      _storage.write(key: _authDisplayName, value: displayName),
      _storage.write(key: _authPasswordHash, value: passwordHash),
      _storage.write(key: _authSignedIn, value: signedIn.toString()),
    ]);
  }
}

class LocalAuthSession {
  const LocalAuthSession({
    required this.email,
    required this.displayName,
    required this.signedIn,
  });

  final String email;
  final String displayName;
  final bool signedIn;
}

class LocalAuthAccount extends LocalAuthSession {
  const LocalAuthAccount({
    required super.email,
    required super.displayName,
    required super.signedIn,
    required this.passwordHash,
  });

  final String passwordHash;
}
