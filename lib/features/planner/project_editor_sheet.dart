import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/i18n/app_localizations.dart';
import '../../models/productivity_models.dart';
import '../home/app_controller.dart';

Future<void> showProjectEditorSheet(
  BuildContext context,
  WidgetRef ref, {
  LifeProject? project,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => _ProjectEditorSheet(project: project),
  );
}

class _ProjectEditorSheet extends ConsumerStatefulWidget {
  const _ProjectEditorSheet({this.project});

  final LifeProject? project;

  @override
  ConsumerState<_ProjectEditorSheet> createState() =>
      _ProjectEditorSheetState();
}

class _ProjectEditorSheetState extends ConsumerState<_ProjectEditorSheet> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _sectionId;

  bool get _isEditing => widget.project != null;

  @override
  void initState() {
    super.initState();
    final project = widget.project;
    if (project != null) {
      _titleController.text = project.title;
      _descriptionController.text = project.description;
      _sectionId = project.sectionId;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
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
                    _isEditing ? text.t('edit_project') : text.t('projects'),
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
                labelText: text.t('project_name'),
                prefixIcon: const Icon(Icons.account_tree_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descriptionController,
              minLines: 3,
              maxLines: 6,
              decoration: InputDecoration(
                labelText: text.t('description'),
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
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _sectionId == null ? null : _saveProject,
              icon: const Icon(Icons.save_outlined),
              label: Text(text.t('save')),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveProject() async {
    final title = _titleController.text.trim();
    if (title.isEmpty || _sectionId == null) return;

    final controller = ref.read(appControllerProvider.notifier);
    if (_isEditing) {
      final original = widget.project!;
      await controller.updateProject(
        original.copyWith(
          title: title,
          description: _descriptionController.text.trim(),
          sectionId: _sectionId!,
        ),
      );
    } else {
      await controller.addProject(
        title: title,
        description: _descriptionController.text,
        sectionId: _sectionId!,
      );
    }

    if (mounted) Navigator.of(context).pop();
  }
}
