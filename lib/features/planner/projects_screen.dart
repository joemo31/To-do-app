import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/i18n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../models/productivity_models.dart';
import '../home/app_controller.dart';
import 'project_editor_sheet.dart';
import 'task_editor_sheet.dart';

class ProjectsScreen extends ConsumerWidget {
  const ProjectsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    final state = ref.watch(appControllerProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showProjectEditorSheet(context, ref),
        icon: const Icon(Icons.add),
        label: Text(text.t('projects')),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(text.t('projects'),
                      style: Theme.of(context).textTheme.displaySmall),
                  const SizedBox(height: 8),
                  Text(
                    state.localeCode == 'ar'
                        ? 'قسّم أي مشروع إلى فروع واضحة، ثم اربط المهام والخطط والملفات والموارد بكل فرع.'
                        : 'Split projects into branches, then attach tasks, plans, files, and resources to each branch.',
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
            sliver: SliverList.separated(
              itemCount: state.projects.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                return _ProjectCard(project: state.projects[index]);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ProjectCard extends ConsumerWidget {
  const _ProjectCard({required this.project});

  final LifeProject project;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppTheme.coral.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.rocket_launch_outlined,
                    color: AppTheme.coral,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(project.title,
                          style: Theme.of(context).textTheme.titleLarge),
                      if (project.description.isNotEmpty)
                        Text(
                          project.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: text.t('edit'),
                  onSelected: (value) async {
                    if (value == 'edit') {
                      await showProjectEditorSheet(context, ref,
                          project: project);
                    } else if (value == 'delete') {
                      await _confirmDeleteProject(context, ref);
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
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: project.progress,
              minHeight: 8,
              color: AppTheme.coral,
              backgroundColor: AppTheme.line,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 8),
            Text(
              '${text.t('project_progress')}: ${(project.progress * 100).round()}% - ${project.taskCount} ${text.t('tasks')}',
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final narrow = constraints.maxWidth < 620;
                return Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final branch in project.branches)
                      SizedBox(
                        width: narrow
                            ? constraints.maxWidth
                            : (constraints.maxWidth - 10) / 2,
                        child: _BranchPanel(branch: branch),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeleteProject(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final text = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(text.t('delete_project')),
        content: Text('${project.title}\n${text.t('delete_warning')}'),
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
      await ref.read(appControllerProvider.notifier).deleteProject(project.id);
    }
  }
}

class _BranchPanel extends ConsumerWidget {
  const _BranchPanel({required this.branch});

  final ProjectBranch branch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.porcelain,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  branch.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Text('${(branch.progress * 100).round()}%'),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: branch.progress,
            minHeight: 6,
            color: AppTheme.blue,
            backgroundColor: AppTheme.line,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 10),
          for (final task in branch.tasks)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              controlAffinity: ListTileControlAffinity.leading,
              value: task.completedToday,
              title: Text(task.title),
              secondary: PopupMenuButton<String>(
                tooltip: AppLocalizations.of(context).t('edit'),
                onSelected: (value) async {
                  if (value == 'edit') {
                    await showTaskEditorSheet(context, ref, task: task);
                  } else if (value == 'delete') {
                    await _confirmDeleteTask(context, ref, task);
                  }
                },
                itemBuilder: (context) {
                  final text = AppLocalizations.of(context);
                  return [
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
                  ];
                },
              ),
              onChanged: (_) => ref
                  .read(appControllerProvider.notifier)
                  .toggleTaskToday(task.id),
            ),
        ],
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
