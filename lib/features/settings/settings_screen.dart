import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/i18n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../repositories/secure_settings_repository.dart';
import '../auth/auth_controller.dart';
import '../home/app_controller.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _apiKeyController = TextEditingController();
  bool _smartReminders = true;
  bool _morningReview = true;
  bool _bedtimeReview = true;

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final state = ref.watch(appControllerProvider);
    final auth = ref.watch(authControllerProvider);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(text.t('settings'),
                    style: Theme.of(context).textTheme.displaySmall),
                const SizedBox(height: 18),
                _SettingsPanel(
                  title: text.t('account'),
                  icon: Icons.account_circle_outlined,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _StatusRow(
                        icon: Icons.verified_user_outlined,
                        title: auth.displayName.isEmpty
                            ? text.t('account')
                            : auth.displayName,
                        subtitle:
                            '${text.t('signed_in_as')} ${auth.email.isEmpty ? '-' : auth.email}',
                        color: AppTheme.mint,
                      ),
                      OutlinedButton.icon(
                        onPressed: () =>
                            ref.read(authControllerProvider.notifier).signOut(),
                        icon: const Icon(Icons.logout),
                        label: Text(text.t('logout')),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _SettingsPanel(
                  title: text.t('language'),
                  icon: Icons.language,
                  child: SegmentedButton<String>(
                    segments: [
                      ButtonSegment(
                        value: 'ar',
                        icon: const Icon(Icons.format_textdirection_r_to_l),
                        label: Text(text.t('arabic')),
                      ),
                      ButtonSegment(
                        value: 'en',
                        icon: const Icon(Icons.format_textdirection_l_to_r),
                        label: Text(text.t('english')),
                      ),
                    ],
                    selected: {state.localeCode},
                    onSelectionChanged: (selection) => ref
                        .read(appControllerProvider.notifier)
                        .setLocale(selection.first),
                  ),
                ),
                const SizedBox(height: 14),
                _SettingsPanel(
                  title: text.t('notifications'),
                  icon: Icons.notifications_active_outlined,
                  child: Column(
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(text.t('smart_reminders')),
                        value: _smartReminders,
                        onChanged: (value) =>
                            setState(() => _smartReminders = value),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(text.t('morning_review')),
                        value: _morningReview,
                        onChanged: (value) =>
                            setState(() => _morningReview = value),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(text.t('bedtime_review')),
                        value: _bedtimeReview,
                        onChanged: (value) =>
                            setState(() => _bedtimeReview = value),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _SettingsPanel(
                  title: text.t('security'),
                  icon: Icons.security_outlined,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _StatusRow(
                        icon: Icons.lock_outline,
                        title: text.t('local_secure_storage'),
                        subtitle: text.t('private_by_design'),
                        color: AppTheme.mint,
                      ),
                      _StatusRow(
                        icon: Icons.cloud_sync_outlined,
                        title: text.t('cloud_sync_ready'),
                        subtitle: text.t('sync_ready'),
                        color: AppTheme.blue,
                      ),
                      _StatusRow(
                        icon: Icons.backup_outlined,
                        title: text.t('backup_restore'),
                        subtitle: text.t('backup_ready'),
                        color: AppTheme.gold,
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _apiKeyController,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: text.t('api_key'),
                          hintText: text.t('api_key_hint'),
                          prefixIcon: const Icon(Icons.key_outlined),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () async {
                                await ref
                                    .read(appControllerProvider.notifier)
                                    .saveAiApiKey(_apiKeyController.text);
                                _apiKeyController.clear();
                                setState(() {});
                              },
                              icon: const Icon(Icons.save_outlined),
                              label: Text(text.t('save_key')),
                            ),
                          ),
                          const SizedBox(width: 10),
                          IconButton.outlined(
                            tooltip: text.t('clear_key'),
                            onPressed: () async {
                              await ref
                                  .read(appControllerProvider.notifier)
                                  .clearAiApiKey();
                              setState(() {});
                            },
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      FutureBuilder<String?>(
                        future: ref
                            .read(secureSettingsRepositoryProvider)
                            .readAiApiKey(),
                        builder: (context, snapshot) {
                          final hasKey =
                              snapshot.hasData && snapshot.data!.isNotEmpty;
                          return Text(
                            hasKey
                                ? (state.localeCode == 'ar'
                                    ? 'يوجد مفتاح محفوظ بأمان.'
                                    : 'A key is stored securely.')
                                : (state.localeCode == 'ar'
                                    ? 'لا يوجد مفتاح محفوظ.'
                                    : 'No key stored yet.'),
                            style: Theme.of(context).textTheme.bodySmall,
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: () => ref
                      .read(appControllerProvider.notifier)
                      .resetStarterTemplates(),
                  icon: const Icon(Icons.refresh),
                  label: Text(text.t('starter_templates')),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SettingsPanel extends StatelessWidget {
  const _SettingsPanel({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, color: AppTheme.mint),
                const SizedBox(width: 8),
                Text(title, style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                Text(subtitle),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
