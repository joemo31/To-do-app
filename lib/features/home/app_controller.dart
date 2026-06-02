import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/date_keys.dart';
import '../../models/productivity_models.dart';
import '../../repositories/ai_assistant_service.dart';
import '../../repositories/app_repository.dart';
import '../../repositories/secure_settings_repository.dart';
import '../templates/starter_templates.dart';

final appControllerProvider =
    StateNotifierProvider<AppController, AppState>((ref) {
  return AppController(
    repository: ref.watch(appRepositoryProvider),
    secureSettingsRepository: ref.watch(secureSettingsRepositoryProvider),
    aiAssistantService: ref.watch(aiAssistantProvider),
  );
});

class AppController extends StateNotifier<AppState> {
  AppController({
    required AppDataRepository repository,
    required SecureSettingsRepository secureSettingsRepository,
    required AiAssistantService aiAssistantService,
  })  : _repository = repository,
        _secureSettingsRepository = secureSettingsRepository,
        _aiAssistantService = aiAssistantService,
        super(AppState.loading()) {
    unawaited(load());
  }

  final AppDataRepository _repository;
  final SecureSettingsRepository _secureSettingsRepository;
  final AiAssistantService _aiAssistantService;
  final _uuid = const Uuid();

  Future<void> load() async {
    final saved = await _repository.load();
    state = saved ?? StarterTemplates.build();
    await _save();
  }

  Future<void> setLocale(String localeCode) async {
    state = state.copyWith(localeCode: localeCode);
    await _save();
  }

  Future<void> resetStarterTemplates() async {
    state = StarterTemplates.build().copyWith(localeCode: state.localeCode);
    await _save();
  }

  Future<void> addQuickTask({
    required String title,
    required String sectionId,
    String notes = '',
    TaskKind kind = TaskKind.check,
    List<PlanStep> steps = const [],
  }) async {
    if (title.trim().isEmpty) return;
    final task = LifeTask(
      id: _uuid.v4(),
      sectionId: sectionId,
      title: title.trim(),
      notes: notes.trim(),
      kind: kind,
      repeatCadence:
          kind == TaskKind.habit ? RepeatCadence.daily : RepeatCadence.none,
      createdAt: DateTime.now(),
      steps: steps,
    );

    state = state.copyWith(tasks: [task, ...state.tasks]);
    await _save();
  }

  Future<void> toggleTaskToday(String taskId) async {
    final today = DateTime.now();
    state = state.copyWith(
      tasks: [
        for (final task in state.tasks)
          if (task.id == taskId) task.toggledFor(today) else task,
      ],
      projects: [
        for (final project in state.projects)
          project.copyWith(
            branches: [
              for (final branch in project.branches)
                branch.copyWith(
                  tasks: [
                    for (final task in branch.tasks)
                      if (task.id == taskId) task.toggledFor(today) else task,
                  ],
                ),
            ],
          ),
      ],
    );
    await _save();
  }

  Future<void> updateTask(LifeTask updatedTask) async {
    state = state.copyWith(
      tasks: [
        for (final task in state.tasks)
          if (task.id == updatedTask.id) updatedTask else task,
      ],
      projects: [
        for (final project in state.projects)
          project.copyWith(
            branches: [
              for (final branch in project.branches)
                branch.copyWith(
                  tasks: [
                    for (final task in branch.tasks)
                      if (task.id == updatedTask.id) updatedTask else task,
                  ],
                ),
            ],
          ),
      ],
    );
    await _save();
  }

  Future<void> deleteTask(String taskId) async {
    state = state.copyWith(
      tasks: [
        for (final task in state.tasks)
          if (task.id != taskId) task,
      ],
      projects: [
        for (final project in state.projects)
          project.copyWith(
            branches: [
              for (final branch in project.branches)
                branch.copyWith(
                  tasks: [
                    for (final task in branch.tasks)
                      if (task.id != taskId) task,
                  ],
                ),
            ],
          ),
      ],
    );
    await _save();
  }

  Future<void> togglePlanStep(String taskId, String stepId) async {
    state = state.copyWith(
      tasks: [
        for (final task in state.tasks)
          if (task.id == taskId)
            task.copyWith(
              steps: [
                for (final step in task.steps)
                  if (step.id == stepId)
                    step.copyWith(done: !step.done)
                  else
                    step,
              ],
            )
          else
            task,
      ],
    );
    await _save();
  }

  Future<AiGeneratedPlan?> generateAiPlan(String goal) async {
    if (goal.trim().isEmpty) return null;
    final apiKey = await _secureSettingsRepository.readAiApiKey();
    final plan = await _aiAssistantService.generatePlan(
      goal: goal.trim(),
      localeCode: state.localeCode,
      apiKey: apiKey,
    );

    state = state.copyWith(aiPlans: [plan, ...state.aiPlans]);
    await _save();
    return plan;
  }

  Future<void> deleteAiPlan(String planId) async {
    state = state.copyWith(
      aiPlans: [
        for (final plan in state.aiPlans)
          if (plan.id != planId) plan,
      ],
    );
    await _save();
  }

  Future<void> updateProject(LifeProject updatedProject) async {
    state = state.copyWith(
      projects: [
        for (final project in state.projects)
          if (project.id == updatedProject.id) updatedProject else project,
      ],
    );
    await _save();
  }

  Future<void> addProject({
    required String title,
    required String sectionId,
    String description = '',
  }) async {
    if (title.trim().isEmpty) return;
    final project = LifeProject(
      id: _uuid.v4(),
      sectionId: sectionId,
      title: title.trim(),
      description: description.trim(),
      branches: [
        ProjectBranch(id: _uuid.v4(), title: 'research'),
        ProjectBranch(id: _uuid.v4(), title: 'finances'),
        ProjectBranch(id: _uuid.v4(), title: 'execution'),
        ProjectBranch(id: _uuid.v4(), title: 'marketing'),
      ],
    );

    state = state.copyWith(projects: [project, ...state.projects]);
    await _save();
  }

  Future<void> deleteProject(String projectId) async {
    state = state.copyWith(
      projects: [
        for (final project in state.projects)
          if (project.id != projectId) project,
      ],
      tasks: [
        for (final task in state.tasks)
          if (task.projectId != projectId) task,
      ],
    );
    await _save();
  }

  Future<void> addAiPlanToPlanner(AiGeneratedPlan plan) async {
    final sectionId = _bestSectionFor(plan.title);
    final task = LifeTask(
      id: _uuid.v4(),
      sectionId: sectionId,
      title: plan.title,
      notes: plan.summary,
      kind: TaskKind.plan,
      priority: TaskPriority.high,
      estimatedMinutes: plan.estimatedMinutes,
      repeatCadence: RepeatCadence.weekly,
      steps: [
        for (final step in plan.roadmap) PlanStep(id: _uuid.v4(), title: step),
      ],
      resources: plan.resources,
      reminders: [
        ReminderRule(
          id: _uuid.v4(),
          label: state.localeCode == 'ar' ? 'مراجعة صباحية' : 'Morning review',
          timeLabel: '08:00',
          smart: true,
          cadence: RepeatCadence.daily,
        ),
      ],
      createdAt: DateTime.now(),
    );

    state = state.copyWith(tasks: [task, ...state.tasks]);
    await _save();
  }

  Future<void> saveAiApiKey(String value) async {
    if (value.trim().isEmpty) return;
    await _secureSettingsRepository.saveAiApiKey(value.trim());
  }

  Future<void> clearAiApiKey() {
    return _secureSettingsRepository.clearAiApiKey();
  }

  List<LifeTask> todayTasks() {
    final today = DateTime.now();
    return state.tasks
        .where((task) =>
            !task.archived &&
            (task.repeatCadence == RepeatCadence.daily ||
                task.dueDate == null ||
                DateKeys.isSameDay(task.dueDate!, today)))
        .toList();
  }

  List<LifeTask> overdueTasks() {
    final todayKey = DateKeys.dayKey(DateTime.now());
    return state.tasks
        .where((task) =>
            !task.archived &&
            task.dueDate != null &&
            DateKeys.dayKey(task.dueDate!).compareTo(todayKey) < 0 &&
            !task.completedToday)
        .toList();
  }

  String _bestSectionFor(String value) {
    final lower = value.toLowerCase();
    if (lower.contains('business') ||
        lower.contains('startup') ||
        value.contains('مشروع') ||
        value.contains('بزنس')) {
      return 'business';
    }
    if (lower.contains('language') ||
        lower.contains('learn') ||
        value.contains('تعلم') ||
        value.contains('لغة')) {
      return 'learning';
    }
    if (value.contains('صلاة') ||
        value.contains('قرآن') ||
        value.contains('ذكر')) {
      return 'religious';
    }
    return state.sections.isEmpty ? 'personal' : state.sections.first.id;
  }

  Future<void> _save() {
    return _repository.save(state.copyWith(isLoaded: true));
  }
}
