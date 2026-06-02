import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final authGatewayProvider = Provider<AuthGateway?>((ref) => null);

abstract class AuthGateway {
  bool get isConfigured;

  Future<AuthGatewaySession?> currentSession();

  Future<AuthGatewaySession> signUp({
    required String displayName,
    required String email,
    required String password,
  });

  Future<AuthGatewaySession> signIn({
    required String email,
    required String password,
  });

  Future<void> signOut();
}

class AuthGatewaySession {
  const AuthGatewaySession({
    required this.email,
    required this.displayName,
    required this.signedIn,
    this.needsEmailConfirmation = false,
  });

  final String email;
  final String displayName;
  final bool signedIn;
  final bool needsEmailConfirmation;
}

class SupabaseAuthGateway implements AuthGateway {
  SupabaseAuthGateway(this._client);

  final SupabaseClient _client;

  @override
  bool get isConfigured => true;

  @override
  Future<AuthGatewaySession?> currentSession() async {
    final session = _client.auth.currentSession;
    final user = _client.auth.currentUser;
    if (session == null || user == null) return null;

    return AuthGatewaySession(
      email: user.email ?? '',
      displayName: _displayName(user),
      signedIn: true,
    );
  }

  @override
  Future<AuthGatewaySession> signUp({
    required String displayName,
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signUp(
      email: email,
      password: password,
      data: {'display_name': displayName},
    );

    final user = response.user;
    if (user == null) {
      throw const AuthException('Unable to create account.');
    }

    return AuthGatewaySession(
      email: user.email ?? email,
      displayName: _displayName(user, fallback: displayName),
      signedIn: response.session != null,
      needsEmailConfirmation: response.session == null,
    );
  }

  @override
  Future<AuthGatewaySession> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );

    final user = response.user;
    if (user == null) {
      throw const AuthException('Unable to sign in.');
    }

    return AuthGatewaySession(
      email: user.email ?? email,
      displayName: _displayName(user),
      signedIn: response.session != null,
    );
  }

  @override
  Future<void> signOut() {
    return _client.auth.signOut();
  }

  String _displayName(User user, {String fallback = ''}) {
    final value = user.userMetadata?['display_name'];
    if (value is String && value.trim().isNotEmpty) return value.trim();
    if (fallback.trim().isNotEmpty) return fallback.trim();
    return user.email?.split('@').first ?? '';
  }
}
