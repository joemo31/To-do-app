import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../repositories/auth_gateway.dart';
import '../../repositories/secure_settings_repository.dart';

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(
    secureSettingsRepository: ref.watch(secureSettingsRepositoryProvider),
    authGateway: ref.watch(authGatewayProvider),
  );
});

class AuthState {
  const AuthState({
    required this.isLoaded,
    required this.isSignedIn,
    this.email = '',
    this.displayName = '',
    this.errorMessage,
  });

  final bool isLoaded;
  final bool isSignedIn;
  final String email;
  final String displayName;
  final String? errorMessage;

  factory AuthState.loading() {
    return const AuthState(isLoaded: false, isSignedIn: false);
  }

  AuthState copyWith({
    bool? isLoaded,
    bool? isSignedIn,
    String? email,
    String? displayName,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      isLoaded: isLoaded ?? this.isLoaded,
      isSignedIn: isSignedIn ?? this.isSignedIn,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class AuthController extends StateNotifier<AuthState> {
  AuthController({
    required SecureSettingsRepository secureSettingsRepository,
    required AuthGateway? authGateway,
  })  : _settings = secureSettingsRepository,
        _authGateway = authGateway,
        super(AuthState.loading()) {
    unawaited(load());
  }

  final SecureSettingsRepository _settings;
  final AuthGateway? _authGateway;

  Future<void> load() async {
    final remoteSession = await _authGateway?.currentSession();
    if (remoteSession != null) {
      state = AuthState(
        isLoaded: true,
        isSignedIn: remoteSession.signedIn,
        email: remoteSession.email,
        displayName: remoteSession.displayName,
      );
      return;
    }

    final session = await _settings.readLocalAuthSession();
    state = AuthState(
      isLoaded: true,
      isSignedIn: session?.signedIn ?? false,
      email: session?.email ?? '',
      displayName: session?.displayName ?? '',
    );
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    if (name.trim().isEmpty || email.trim().isEmpty || password.length < 8) {
      state = state.copyWith(
        isLoaded: true,
        errorMessage: 'Please enter a name, email, and 8+ character password.',
      );
      return false;
    }

    final normalizedEmail = email.trim().toLowerCase();

    final remote = _authGateway;
    if (remote != null && remote.isConfigured) {
      try {
        final session = await remote.signUp(
          displayName: name.trim(),
          email: normalizedEmail,
          password: password,
        );
        state = AuthState(
          isLoaded: true,
          isSignedIn: session.signedIn,
          email: session.email,
          displayName: session.displayName,
          errorMessage: session.needsEmailConfirmation
              ? 'Account created. Confirm your email, then log in.'
              : null,
        );
        return session.signedIn;
      } on AuthException catch (error) {
        state = state.copyWith(
          isLoaded: true,
          isSignedIn: false,
          errorMessage: error.message,
        );
        return false;
      } catch (_) {
        state = state.copyWith(
          isLoaded: true,
          isSignedIn: false,
          errorMessage: 'Unable to create account. Please try again.',
        );
        return false;
      }
    }

    await _settings.saveLocalAuthAccount(
      email: normalizedEmail,
      displayName: name.trim(),
      passwordHash: _hashPassword(normalizedEmail, password),
      signedIn: true,
    );
    state = AuthState(
      isLoaded: true,
      isSignedIn: true,
      email: normalizedEmail,
      displayName: name.trim(),
    );
    return true;
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    final account = await _settings.readLocalAuthAccount();
    final normalizedEmail = email.trim().toLowerCase();

    final remote = _authGateway;
    if (remote != null && remote.isConfigured) {
      try {
        final session = await remote.signIn(
          email: normalizedEmail,
          password: password,
        );
        state = AuthState(
          isLoaded: true,
          isSignedIn: session.signedIn,
          email: session.email,
          displayName: session.displayName,
        );
        return session.signedIn;
      } on AuthException catch (error) {
        state = state.copyWith(
          isLoaded: true,
          isSignedIn: false,
          errorMessage: error.message,
        );
        return false;
      } catch (_) {
        state = state.copyWith(
          isLoaded: true,
          isSignedIn: false,
          errorMessage: 'Unable to log in. Please try again.',
        );
        return false;
      }
    }

    if (account == null ||
        account.email != normalizedEmail ||
        account.passwordHash != _hashPassword(normalizedEmail, password)) {
      state = state.copyWith(
        isLoaded: true,
        isSignedIn: false,
        errorMessage: 'Email or password is not correct.',
      );
      return false;
    }

    await _settings.saveLocalAuthAccount(
      email: account.email,
      displayName: account.displayName,
      passwordHash: account.passwordHash,
      signedIn: true,
    );
    state = AuthState(
      isLoaded: true,
      isSignedIn: true,
      email: account.email,
      displayName: account.displayName,
    );
    return true;
  }

  Future<void> signOut() async {
    final remote = _authGateway;
    if (remote != null && remote.isConfigured) {
      await remote.signOut();
      state = const AuthState(isLoaded: true, isSignedIn: false);
      return;
    }

    final account = await _settings.readLocalAuthAccount();
    if (account != null) {
      await _settings.saveLocalAuthAccount(
        email: account.email,
        displayName: account.displayName,
        passwordHash: account.passwordHash,
        signedIn: false,
      );
    }
    state = const AuthState(isLoaded: true, isSignedIn: false);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  String _hashPassword(String email, String password) {
    final bytes = utf8.encode('life_os_local_v1:$email:$password');
    return sha256.convert(bytes).toString();
  }
}
