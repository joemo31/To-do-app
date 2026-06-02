import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/productivity_models.dart';

abstract class AppDataRepository {
  Future<AppState?> load();
  Future<void> save(AppState state);
  Future<void> clear();
}

final appRepositoryProvider = Provider<AppDataRepository>(
  (ref) => throw UnimplementedError('AppDataRepository must be provided'),
);

class SharedPreferencesAppRepository implements AppDataRepository {
  SharedPreferencesAppRepository(this._preferences);

  static const _stateKey = 'life_os_state_v1';

  final SharedPreferences _preferences;

  @override
  Future<AppState?> load() async {
    final encoded = _preferences.getString(_stateKey);
    if (encoded == null || encoded.isEmpty) return null;

    try {
      return AppState.fromJson(jsonDecode(encoded) as Map<String, dynamic>);
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  @override
  Future<void> save(AppState state) async {
    await _preferences.setString(_stateKey, jsonEncode(state.toJson()));
  }

  @override
  Future<void> clear() async {
    await _preferences.remove(_stateKey);
  }
}
