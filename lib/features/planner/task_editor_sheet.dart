import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/i18n/app_localizations.dart';
import '../../models/productivity_models.dart';
import '../home/app_controller.dart';

Future<void> showTaskEditorSheet(
  BuildContext context,
  WidgetRef ref, {
  LifeTask? task,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => _TaskEditorSheet(task: task),
  );
}

class _TaskEditorSheet extends ConsumerStatefulWidget {
  const _TaskEditorSheet({this.task});

  final LifeTask? task;

  @override
  ConsumerState<_TaskEditorSheet> createState() => _TaskEditorSheetState();
}

class _TaskEditorSheetState extends ConsumerState<_TaskEditorSheet> {
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  final _stepsController = TextEditingController();
  TaskKind _kind = TaskKind.check;
  String? _sectionId;

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    if (task != null) {
      _titleController.text = task.title;
      _notesController.text = task.notes;
      _stepsController.text = task.steps.map((step) => step.title).join('\n');
      _kind = task.kind == TaskKind.projectTask ? TaskKind.plan : task.kind;
      _sectionId = task.sectionId;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    _stepsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final state = ref.watch(appControllerProvider);
    _sectionId ??= state.sections.isEmpty ? null : state.sections.first.id;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _isEditing ? text.t('edit_task') : text.t('add_task'),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  tooltip: text.t('cancel'),
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _titleController,
              autofocus: true,
              decoration: InputDecoration(
                labelText: text.t('task_name'),
                prefixIcon: const Icon(Icons.edit_note),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesController,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: text.t('notes'),
                prefixIcon: const Icon(Icons.notes_outlined),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _sectionId,
              decoration: InputDecoration(
                labelText: text.t('sections'),
                prefixIcon: const Icon(Icons.folder_outlined),
              ),
              items: [
                for (final section in state.sections)
                  DropdownMenuItem<String>(
                    value: section.id,
                    child: Text(section.title(state.localeCode)),
                  ),
              ],
              onChanged: (value) => setState(() => _sectionId = value),
            ),
            const SizedBox(height: 14),
            SegmentedButton<TaskKind>(
              segments: const [
                ButtonSegment(
                  value: TaskKind.check,
                  icon: Icon(Icons.check_box_outlined),
                  label: Text('Check'),
                ),
                ButtonSegment(
                  value: TaskKind.plan,
                  icon: Icon(Icons.format_list_numbered),
                  label: Text('Plan'),
                ),
                ButtonSegment(
                  value: TaskKind.habit,
                  icon: Icon(Icons.local_fire_department_outlined),
                  label: Text('Habit'),
                ),
              ],
              selected: {_kind},
              onSelectionChanged: (value) {
                setState(() => _kind = value.first);
              },
            ),
            if (_kind == TaskKind.plan) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _stepsController,
                minLines: 3,
                maxLines: 7,
                decoration: InputDecoration(
                  labelText: text.t('recommended_plan'),
                  hintText: state.localeCode == 'ar'
                      ? 'اكتب كل خطوة في سطر مستقل'
                      : 'Write one step per line',
                  prefixIcon: const Icon(Icons.format_list_numbered),
                ),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _sectionId == null ? null : _saveTask,
              icon: Icon(_isEditing ? Icons.save_outlined : Icons.add),
              label: Text(text.t('save')),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveTask() async {
    final title = _titleController.text.trim();
    if (title.isEmpty || _sectionId == null) return;

    final steps = _buildSteps();
    final controller = ref.read(appControllerProvider.notifier);

    if (_isEditing) {
      final original = widget.task!;
      await controller.updateTask(
        original.copyWith(
          title: title,
          notes: _notesController.text.trim(),
          sectionId: _sectionId!,
          kind: _kind,
          steps: _kind == TaskKind.plan ? steps : const [],
        ),
      );
    } else {
      await controller.addQuickTask(
        title: title,
        notes: _notesController.text,
        sectionId: _sectionId!,
        kind: _kind,
        steps: _kind == TaskKind.plan ? steps : const [],
      );
    }

    if (mounted) Navigator.of(context).pop();
  }

  List<PlanStep> _buildSteps() {
    final existing = {
      for (final step in widget.task?.steps ?? const <PlanStep>[])
        step.title: step,
    };

    return _stepsController.text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .map(
          (line) =>
              existing[line] ??
              PlanStep(
                id: '${DateTime.now().microsecondsSinceEpoch}-$line',
                title: line,
              ),
        )
        .toList();
  }
}
