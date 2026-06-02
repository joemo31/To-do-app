import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/i18n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../models/productivity_models.dart';
import '../home/app_controller.dart';
import 'task_editor_sheet.dart';

class PlannerScreen extends ConsumerStatefulWidget {
  const PlannerScreen({super.key});

  @override
  ConsumerState<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends ConsumerState<PlannerScreen> {
  final _searchController = TextEditingController();
  String _selectedSection = 'all';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final state = ref.watch(appControllerProvider);
    final locale = state.localeCode;
    final query = _searchController.text.trim().toLowerCase();
    final tasks = state.tasks.where((task) {
      final inSection =
          _selectedSection == 'all' || task.sectionId == _selectedSection;
      final searchable = [
        task.displayTitle(locale),
        task.notes,
        ...task.steps.map((step) => step.title),
        ...task.resources.map((resource) => resource.title),
      ].join(' ').toLowerCase();
      return inSection && (query.isEmpty || searchable.contains(query));
    }).toList();

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showTaskEditorSheet(context, ref),
        icon: const Icon(Icons.add),
        label: Text(text.t('add_task')),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _PlannerHeader(
                    total: state.tasks.length,
                    done:
                        state.tasks.where((task) => task.completedToday).length,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: text.t('search'),
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: text.t('cancel'),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                              icon: const Icon(Icons.close),
                            ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _SectionSelector(
                    selected: _selectedSection,
                    sections: state.sections,
                    localeCode: locale,
                    onSelected: (value) =>
                        setState(() => _selectedSection = value),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          if (tasks.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: Text(text.t('no_results'))),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
              sliver: SliverList.separated(
                itemCount: tasks.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final task = tasks[index];
                  final section = state.sections.firstWhere(
                    (item) => item.id == task.sectionId,
                    orElse: () => state.sections.first,
                  );
                  return _TaskCard(
                    task: task,
                    section: section,
                    localeCode: locale,
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _PlannerHeader extends StatelessWidget {
  const _PlannerHeader({required this.total, required this.done});

  final int total;
  final int done;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final ratio = total == 0 ? 0.0 : done / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(text.t('planner'),
            style: Theme.of(context).textTheme.displaySmall),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: LinearProgressIndicator(
                value: ratio,
                backgroundColor: AppTheme.line,
                color: AppTheme.mint,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 12),
            Text('${(ratio * 100).round()}%'),
          ],
        ),
      ],
    );
  }
}

class _SectionSelector extends StatelessWidget {
  const _SectionSelector({
    required this.selected,
    required this.sections,
    required this.localeCode,
    required this.onSelected,
  });

  final String selected;
  final List<AppSection> sections;
  final String localeCode;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: sections.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final id = index == 0 ? 'all' : sections[index - 1].id;
          final label = index == 0
              ? text.t('all')
              : sections[index - 1].title(localeCode);
          return ChoiceChip(
            label: Text(label),
            selected: selected == id,
            onSelected: (_) => onSelected(id),
          );
        },
      ),
    );
  }
}

class _TaskCard extends ConsumerWidget {
  const _TaskCard({
    required this.task,
    required this.section,
    required this.localeCode,
  });

  final LifeTask task;
  final AppSection section;
  final String localeCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    final color = Color(section.colorHex);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: task.completedToday,
                  onChanged: (_) => ref
                      .read(appControllerProvider.notifier)
                      .toggleTaskToday(task.id),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _KindPill(task: task),
                          _SectionPill(section: section, color: color),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        task.displayTitle(localeCode),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      if (task.notes.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(task.notes),
                      ],
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: text.t('edit'),
                  onSelected: (value) async {
                    if (value == 'edit') {
                      await showTaskEditorSheet(context, ref, task: task);
                    } else if (value == 'delete') {
                      await _confirmDeleteTask(context, ref, task);
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.edit_outlined),
                        title: Text(text.t('edit')),
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.delete_outline),
                        title: Text(text.t('delete')),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (task.steps.isNotEmpty) ...[
              const SizedBox(height: 14),
              LinearProgressIndicator(
                value: task.stepProgress,
                backgroundColor: AppTheme.line,
                color: color,
                minHeight: 7,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 10),
              for (final step in task.steps)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  value: step.done,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(step.title),
                  onChanged: (_) => ref
                      .read(appControllerProvider.notifier)
                      .togglePlanStep(task.id, step.id),
                ),
            ],
            if (task.resources.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(text.t('resources'),
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              for (final resource in task.resources.take(3))
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.link),
                  title: Text(resource.title),
                  subtitle: resource.description.isEmpty
                      ? null
                      : Text(resource.description, maxLines: 1),
                  trailing: const Icon(Icons.open_in_new),
                  onTap: () => launchUrl(
                    Uri.parse(resource.url),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeleteTask(
    BuildContext context,
    WidgetRef ref,
    LifeTask task,
  ) async {
    final text = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(text.t('delete_task')),
        content: Text('${task.title}\n${text.t('delete_warning')}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(text.t('cancel')),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).pop(true),
            icon: const Icon(Icons.delete_outline),
            label: Text(text.t('delete')),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(appControllerProvider.notifier).deleteTask(task.id);
    }
  }
}

class _KindPill extends StatelessWidget {
  const _KindPill({required this.task});

  final LifeTask task;

  @override
  Widget build(BuildContext context) {
    final label = switch (task.kind) {
      TaskKind.check => 'Check',
      TaskKind.plan => 'Plan',
      TaskKind.habit => 'Habit',
      TaskKind.projectTask => 'Project',
    };
    final icon = switch (task.kind) {
      TaskKind.check => Icons.check_box_outlined,
      TaskKind.plan => Icons.format_list_numbered,
      TaskKind.habit => Icons.local_fire_department_outlined,
      TaskKind.projectTask => Icons.account_tree_outlined,
    };
    return _Pill(icon: icon, label: label, color: AppTheme.slate);
  }
}

class _SectionPill extends StatelessWidget {
  const _SectionPill({required this.section, required this.color});

  final AppSection section;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    return _Pill(
      icon: Icons.folder_outlined,
      label: section.title(locale),
      color: color,
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
