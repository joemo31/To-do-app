import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/i18n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../models/productivity_models.dart';
import '../home/app_controller.dart';

class AiCoachScreen extends ConsumerStatefulWidget {
  const AiCoachScreen({super.key});

  @override
  ConsumerState<AiCoachScreen> createState() => _AiCoachScreenState();
}

class _AiCoachScreenState extends ConsumerState<AiCoachScreen> {
  final _goalController = TextEditingController();
  AiGeneratedPlan? _activePlan;
  bool _loading = false;

  @override
  void dispose() {
    _goalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final state = ref.watch(appControllerProvider);
    final plan =
        _activePlan ?? (state.aiPlans.isEmpty ? null : state.aiPlans.first);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(text.t('ai'),
                    style: Theme.of(context).textTheme.displaySmall),
                const SizedBox(height: 8),
                Text(
                  state.localeCode == 'ar'
                      ? 'حوّل أي هدف إلى خطة عملية، جدول، عادات، وموارد تعلم قابلة للتنفيذ.'
                      : 'Turn any goal into an actionable plan, schedule, habits, and learning resources.',
                ),
                const SizedBox(height: 18),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          text.t('describe_goal'),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _goalController,
                          minLines: 3,
                          maxLines: 6,
                          decoration: InputDecoration(
                            hintText: text.t('ai_input_hint'),
                            prefixIcon: const Icon(Icons.auto_awesome),
                          ),
                        ),
                        const SizedBox(height: 14),
                        FilledButton.icon(
                          onPressed: _loading ? null : _generate,
                          icon: _loading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.bolt),
                          label: Text(text.t('generate_plan')),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          text.t('local_ai_notice'),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                if (plan == null)
                  _EmptyAiState(message: text.t('write_goal_first'))
                else
                  _PlanResult(
                    plan: plan,
                    onDelete: () async {
                      await ref
                          .read(appControllerProvider.notifier)
                          .deleteAiPlan(plan.id);
                      if (mounted && _activePlan?.id == plan.id) {
                        setState(() => _activePlan = null);
                      }
                    },
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _generate() async {
    if (_goalController.text.trim().isEmpty) return;
    setState(() => _loading = true);
    final plan = await ref
        .read(appControllerProvider.notifier)
        .generateAiPlan(_goalController.text);
    if (mounted) {
      setState(() {
        _activePlan = plan;
        _loading = false;
      });
    }
  }
}

class _EmptyAiState extends StatelessWidget {
  const _EmptyAiState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppTheme.line),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          const Icon(Icons.auto_awesome, size: 42, color: AppTheme.mint),
          const SizedBox(height: 10),
          Text(message, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}

class _PlanResult extends ConsumerWidget {
  const _PlanResult({required this.plan, required this.onDelete});

  final AiGeneratedPlan plan;
  final Future<void> Function() onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        text.t('recommended_plan'),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: text.t('add_to_planner'),
                      onPressed: () => ref
                          .read(appControllerProvider.notifier)
                          .addAiPlanToPlanner(plan),
                      icon: const Icon(Icons.playlist_add_check),
                    ),
                    const SizedBox(width: 8),
                    IconButton.outlined(
                      tooltip: text.t('delete'),
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(plan.title,
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(plan.summary),
                const SizedBox(height: 16),
                _NumberedList(items: plan.roadmap),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        _PlanSection(
          title: text.t('schedule'),
          icon: Icons.event_available_outlined,
          items: plan.schedule,
        ),
        const SizedBox(height: 14),
        _PlanSection(
          title: text.t('recommended_habits'),
          icon: Icons.local_fire_department_outlined,
          items: plan.recommendedHabits,
        ),
        const SizedBox(height: 14),
        _Resources(resources: plan.resources),
      ],
    );
  }
}

class _NumberedList extends StatelessWidget {
  const _NumberedList({required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var index = 0; index < items.length; index += 1)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: AppTheme.mint.withOpacity(0.14),
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      color: AppTheme.mint,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(items[index])),
              ],
            ),
          ),
      ],
    );
  }
}

class _PlanSection extends StatelessWidget {
  const _PlanSection({
    required this.title,
    required this.icon,
    required this.items,
  });

  final String title;
  final IconData icon;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppTheme.blue),
                const SizedBox(width: 8),
                Text(title, style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
            const SizedBox(height: 10),
            for (final item in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.check_circle,
                        size: 18, color: AppTheme.mint),
                    const SizedBox(width: 8),
                    Expanded(child: Text(item)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Resources extends StatelessWidget {
  const _Resources({required this.resources});

  final List<ResourceLink> resources;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(text.t('resources'),
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            for (final resource in resources)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading:
                    Icon(_resourceIcon(resource.type), color: AppTheme.coral),
                title: Text(resource.title),
                subtitle: resource.description.isEmpty
                    ? null
                    : Text(resource.description),
                trailing: const Icon(Icons.open_in_new),
                onTap: () => launchUrl(
                  Uri.parse(resource.url),
                  mode: LaunchMode.externalApplication,
                ),
              ),
          ],
        ),
      ),
    );
  }

  IconData _resourceIcon(ResourceType type) {
    return switch (type) {
      ResourceType.article => Icons.article_outlined,
      ResourceType.video => Icons.play_circle_outline,
      ResourceType.course => Icons.school_outlined,
      ResourceType.book => Icons.menu_book_outlined,
      ResourceType.tool => Icons.build_circle_outlined,
    };
  }
}
