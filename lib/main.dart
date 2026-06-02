import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/life_os_app.dart';
import 'repositories/app_repository.dart';
import 'repositories/auth_gateway.dart';
import 'repositories/secure_settings_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  final supabaseEnabled =
      supabaseUrl.trim().isNotEmpty && supabaseAnonKey.trim().isNotEmpty;

  if (supabaseEnabled) {
    await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  }

  final preferences = await SharedPreferences.getInstance();
  final repository = SharedPreferencesAppRepository(preferences);
  final secureSettings = SecureSettingsRepository();
  final authGateway =
      supabaseEnabled ? SupabaseAuthGateway(Supabase.instance.client) : null;

  runApp(
    ProviderScope(
      overrides: [
        appRepositoryProvider.overrideWithValue(repository),
        secureSettingsRepositoryProvider.overrideWithValue(secureSettings),
        authGatewayProvider.overrideWithValue(authGateway),
      ],
      child: const LifeOsApp(),
    ),
  );
}
