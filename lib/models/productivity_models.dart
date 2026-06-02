import '../core/utils/date_keys.dart';

enum TaskKind { check, plan, habit, projectTask }

enum TaskPriority { low, medium, high }

enum RepeatCadence { none, daily, weekly, monthly, custom }

enum ResourceType { article, video, course, book, tool }

T _enumFromName<T extends Enum>(List<T> values, String? name, T fallback) {
  return values.firstWhere(
    (value) => value.name == name,
    orElse: () => fallback,
  );
}

class AppSection {
  const AppSection({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.icon,
    required this.colorHex,
    required this.orderIndex,
    this.archived = false,
  });

  final String id;
  final String titleEn;
  final String titleAr;
  final String icon;
  final int colorHex;
  final int orderIndex;
  final bool archived;

  String title(String localeCode) => localeCode == 'ar' ? titleAr : titleEn;

  AppSection copyWith({
    String? id,
    String? titleEn,
    String? titleAr,
    String? icon,
    int? colorHex,
    int? orderIndex,
    bool? archived,
  }) {
    return AppSection(
      id: id ?? this.id,
      titleEn: titleEn ?? this.titleEn,
      titleAr: titleAr ?? this.titleAr,
      icon: icon ?? this.icon,
      colorHex: colorHex ?? this.colorHex,
      orderIndex: orderIndex ?? this.orderIndex,
      archived: archived ?? this.archived,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'titleEn': titleEn,
        'titleAr': titleAr,
        'icon': icon,
        'colorHex': colorHex,
        'orderIndex': orderIndex,
        'archived': archived,
      };

  factory AppSection.fromJson(Map<String, dynamic> json) {
    return AppSection(
      id: json['id'] as String,
      titleEn: json['titleEn'] as String,
      titleAr: json['titleAr'] as String,
      icon: json['icon'] as String,
      colorHex: json['colorHex'] as int,
      orderIndex: json['orderIndex'] as int,
      archived: json['archived'] as bool? ?? false,
    );
  }
}

class PlanStep {
  const PlanStep({
    required this.id,
    required this.title,
    this.done = false,
  });

  final String id;
  final String title;
  final bool done;

  PlanStep copyWith({String? id, String? title, bool? done}) {
    return PlanStep(
      id: id ?? this.id,
      title: title ?? this.title,
      done: done ?? this.done,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'done': done,
      };

  factory PlanStep.fromJson(Map<String, dynamic> json) {
    return PlanStep(
      id: json['id'] as String,
      title: json['title'] as String,
      done: json['done'] as bool? ?? false,
    );
  }
}

class ReminderRule {
  const ReminderRule({
    required this.id,
    required this.label,
    required this.timeLabel,
    this.smart = false,
    this.cadence = RepeatCadence.none,
  });

  final String id;
  final String label;
  final String timeLabel;
  final bool smart;
  final RepeatCadence cadence;

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'timeLabel': timeLabel,
        'smart': smart,
        'cadence': cadence.name,
      };

  factory ReminderRule.fromJson(Map<String, dynamic> json) {
    return ReminderRule(
      id: json['id'] as String,
      label: json['label'] as String,
      timeLabel: json['timeLabel'] as String,
      smart: json['smart'] as bool? ?? false,
      cadence: _enumFromName(
        RepeatCadence.values,
        json['cadence'] as String?,
        RepeatCadence.none,
      ),
    );
  }
}

class ResourceLink {
  const ResourceLink({
    required this.title,
    required this.url,
    required this.type,
    this.description = '',
  });

  final String title;
  final String url;
  final ResourceType type;
  final String description;

  Map<String, dynamic> toJson() => {
        'title': title,
        'url': url,
        'type': type.name,
        'description': description,
      };

  factory ResourceLink.fromJson(Map<String, dynamic> json) {
    return ResourceLink(
      title: json['title'] as String,
      url: json['url'] as String,
      type: _enumFromName(
        ResourceType.values,
        json['type'] as String?,
        ResourceType.article,
      ),
      description: json['description'] as String? ?? '',
    );
  }
}

class TaskAttachment {
  const TaskAttachment({
    required this.id,
    required this.name,
    required this.uri,
    required this.mimeType,
  });

  final String id;
  final String name;
  final String uri;
  final String mimeType;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'uri': uri,
        'mimeType': mimeType,
      };

  factory TaskAttachment.fromJson(Map<String, dynamic> json) {
    return TaskAttachment(
      id: json['id'] as String,
      name: json['name'] as String,
      uri: json['uri'] as String,
      mimeType: json['mimeType'] as String,
    );
  }
}

class LifeTask {
  const LifeTask({
    required this.id,
    required this.sectionId,
    required this.title,
    this.titleEn,
    this.notes = '',
    this.kind = TaskKind.check,
    this.priority = TaskPriority.medium,
    this.repeatCadence = RepeatCadence.none,
    this.estimatedMinutes = 15,
    this.projectId,
    this.branchId,
    this.dueDate,
    this.steps = const [],
    this.reminders = const [],
    this.resources = const [],
    this.attachments = const [],
    this.completedDates = const [],
    this.createdAt,
    this.archived = false,
  });

  final String id;
  final String sectionId;
  final String title;
  final String? titleEn;
  final String notes;
  final TaskKind kind;
  final TaskPriority priority;
  final RepeatCadence repeatCadence;
  final int estimatedMinutes;
  final String? projectId;
  final String? branchId;
  final DateTime? dueDate;
  final List<PlanStep> steps;
  final List<ReminderRule> reminders;
  final List<ResourceLink> resources;
  final List<TaskAttachment> attachments;
  final List<String> completedDates;
  final DateTime? createdAt;
  final bool archived;

  String displayTitle(String localeCode) {
    if (localeCode == 'en' && titleEn != null && titleEn!.isNotEmpty) {
      return titleEn!;
    }
    return title;
  }

  bool get isHabit => kind == TaskKind.habit;
  bool get isPlan => kind == TaskKind.plan || steps.isNotEmpty;

  bool completedOn(DateTime date) {
    return completedDates.contains(DateKeys.dayKey(date));
  }

  bool get completedToday => completedOn(DateTime.now());

  double get stepProgress {
    if (steps.isEmpty) {
      return completedToday ? 1 : 0;
    }
    final done = steps.where((step) => step.done).length;
    return done / steps.length;
  }

  int currentStreak([DateTime? anchor]) {
    if (completedDates.isEmpty) return 0;
    var day = anchor ?? DateTime.now();
    var streak = 0;
    while (completedDates.contains(DateKeys.dayKey(day))) {
      streak += 1;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int get longestStreak {
    if (completedDates.isEmpty) return 0;
    final sorted = [...completedDates]..sort();
    var longest = 1;
    var current = 1;
    for (var index = 1; index < sorted.length; index += 1) {
      final previous = DateTime.parse(sorted[index - 1]);
      final next = DateTime.parse(sorted[index]);
      if (next.difference(previous).inDays == 1) {
        current += 1;
        if (current > longest) longest = current;
      } else {
        current = 1;
      }
    }
    return longest;
  }

  LifeTask copyWith({
    String? id,
    String? sectionId,
    String? title,
    String? titleEn,
    String? notes,
    TaskKind? kind,
    TaskPriority? priority,
    RepeatCadence? repeatCadence,
    int? estimatedMinutes,
    String? projectId,
    String? branchId,
    DateTime? dueDate,
    List<PlanStep>? steps,
    List<ReminderRule>? reminders,
    List<ResourceLink>? resources,
    List<TaskAttachment>? attachments,
    List<String>? completedDates,
    DateTime? createdAt,
    bool? archived,
  }) {
    return LifeTask(
      id: id ?? this.id,
      sectionId: sectionId ?? this.sectionId,
      title: title ?? this.title,
      titleEn: titleEn ?? this.titleEn,
      notes: notes ?? this.notes,
      kind: kind ?? this.kind,
      priority: priority ?? this.priority,
      repeatCadence: repeatCadence ?? this.repeatCadence,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      projectId: projectId ?? this.projectId,
      branchId: branchId ?? this.branchId,
      dueDate: dueDate ?? this.dueDate,
      steps: steps ?? this.steps,
      reminders: reminders ?? this.reminders,
      resources: resources ?? this.resources,
      attachments: attachments ?? this.attachments,
      completedDates: completedDates ?? this.completedDates,
      createdAt: createdAt ?? this.createdAt,
      archived: archived ?? this.archived,
    );
  }

  LifeTask toggledFor(DateTime date) {
    final key = DateKeys.dayKey(date);
    final nextDates = [...completedDates];
    if (nextDates.contains(key)) {
      nextDates.remove(key);
    } else {
      nextDates.add(key);
      nextDates.sort();
    }
    return copyWith(completedDates: nextDates);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'sectionId': sectionId,
        'title': title,
        'titleEn': titleEn,
        'notes': notes,
        'kind': kind.name,
        'priority': priority.name,
        'repeatCadence': repeatCadence.name,
        'estimatedMinutes': estimatedMinutes,
        'projectId': projectId,
        'branchId': branchId,
        'dueDate': dueDate?.toIso8601String(),
        'steps': steps.map((step) => step.toJson()).toList(),
        'reminders': reminders.map((reminder) => reminder.toJson()).toList(),
        'resources': resources.map((resource) => resource.toJson()).toList(),
        'attachments':
            attachments.map((attachment) => attachment.toJson()).toList(),
        'completedDates': completedDates,
        'createdAt': createdAt?.toIso8601String(),
        'archived': archived,
      };

  factory LifeTask.fromJson(Map<String, dynamic> json) {
    return LifeTask(
      id: json['id'] as String,
      sectionId: json['sectionId'] as String,
      title: json['title'] as String,
      titleEn: json['titleEn'] as String?,
      notes: json['notes'] as String? ?? '',
      kind: _enumFromName(
        TaskKind.values,
        json['kind'] as String?,
        TaskKind.check,
      ),
      priority: _enumFromName(
        TaskPriority.values,
        json['priority'] as String?,
        TaskPriority.medium,
      ),
      repeatCadence: _enumFromName(
        RepeatCadence.values,
        json['repeatCadence'] as String?,
        RepeatCadence.none,
      ),
      estimatedMinutes: json['estimatedMinutes'] as int? ?? 15,
      projectId: json['projectId'] as String?,
      branchId: json['branchId'] as String?,
      dueDate: json['dueDate'] == null
          ? null
          : DateTime.tryParse(json['dueDate'] as String),
      steps: (json['steps'] as List<dynamic>? ?? [])
          .map((item) => PlanStep.fromJson(item as Map<String, dynamic>))
          .toList(),
      reminders: (json['reminders'] as List<dynamic>? ?? [])
          .map((item) => ReminderRule.fromJson(item as Map<String, dynamic>))
          .toList(),
      resources: (json['resources'] as List<dynamic>? ?? [])
          .map((item) => ResourceLink.fromJson(item as Map<String, dynamic>))
          .toList(),
      attachments: (json['attachments'] as List<dynamic>? ?? [])
          .map((item) => TaskAttachment.fromJson(item as Map<String, dynamic>))
          .toList(),
      completedDates:
          (json['completedDates'] as List<dynamic>? ?? []).cast<String>(),
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.tryParse(json['createdAt'] as String),
      archived: json['archived'] as bool? ?? false,
    );
  }
}

class ProjectBranch {
  const ProjectBranch({
    required this.id,
    required this.title,
    this.tasks = const [],
  });

  final String id;
  final String title;
  final List<LifeTask> tasks;

  double get progress {
    if (tasks.isEmpty) return 0;
    final total = tasks.fold<double>(0, (sum, task) => sum + task.stepProgress);
    return total / tasks.length;
  }

  ProjectBranch copyWith({String? id, String? title, List<LifeTask>? tasks}) {
    return ProjectBranch(
      id: id ?? this.id,
      title: title ?? this.title,
      tasks: tasks ?? this.tasks,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'tasks': tasks.map((task) => task.toJson()).toList(),
      };

  factory ProjectBranch.fromJson(Map<String, dynamic> json) {
    return ProjectBranch(
      id: json['id'] as String,
      title: json['title'] as String,
      tasks: (json['tasks'] as List<dynamic>? ?? [])
          .map((item) => LifeTask.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class LifeProject {
  const LifeProject({
    required this.id,
    required this.sectionId,
    required this.title,
    required this.branches,
    this.description = '',
    this.dueDate,
    this.archived = false,
  });

  final String id;
  final String sectionId;
  final String title;
  final String description;
  final DateTime? dueDate;
  final List<ProjectBranch> branches;
  final bool archived;

  double get progress {
    if (branches.isEmpty) return 0;
    final total =
        branches.fold<double>(0, (sum, branch) => sum + branch.progress);
    return total / branches.length;
  }

  int get taskCount {
    return branches.fold<int>(0, (sum, branch) => sum + branch.tasks.length);
  }

  LifeProject copyWith({
    String? id,
    String? sectionId,
    String? title,
    String? description,
    DateTime? dueDate,
    List<ProjectBranch>? branches,
    bool? archived,
  }) {
    return LifeProject(
      id: id ?? this.id,
      sectionId: sectionId ?? this.sectionId,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      branches: branches ?? this.branches,
      archived: archived ?? this.archived,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'sectionId': sectionId,
        'title': title,
        'description': description,
        'dueDate': dueDate?.toIso8601String(),
        'branches': branches.map((branch) => branch.toJson()).toList(),
        'archived': archived,
      };

  factory LifeProject.fromJson(Map<String, dynamic> json) {
    return LifeProject(
      id: json['id'] as String,
      sectionId: json['sectionId'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      dueDate: json['dueDate'] == null
          ? null
          : DateTime.tryParse(json['dueDate'] as String),
      branches: (json['branches'] as List<dynamic>? ?? [])
          .map((item) => ProjectBranch.fromJson(item as Map<String, dynamic>))
          .toList(),
      archived: json['archived'] as bool? ?? false,
    );
  }
}

class AiGeneratedPlan {
  const AiGeneratedPlan({
    required this.id,
    required this.title,
    required this.summary,
    required this.roadmap,
    required this.schedule,
    required this.recommendedHabits,
    required this.resources,
    required this.estimatedMinutes,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String summary;
  final List<String> roadmap;
  final List<String> schedule;
  final List<String> recommendedHabits;
  final List<ResourceLink> resources;
  final int estimatedMinutes;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'summary': summary,
        'roadmap': roadmap,
        'schedule': schedule,
        'recommendedHabits': recommendedHabits,
        'resources': resources.map((resource) => resource.toJson()).toList(),
        'estimatedMinutes': estimatedMinutes,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AiGeneratedPlan.fromJson(Map<String, dynamic> json) {
    return AiGeneratedPlan(
      id: json['id'] as String,
      title: json['title'] as String,
      summary: json['summary'] as String,
      roadmap: (json['roadmap'] as List<dynamic>? ?? []).cast<String>(),
      schedule: (json['schedule'] as List<dynamic>? ?? []).cast<String>(),
      recommendedHabits:
          (json['recommendedHabits'] as List<dynamic>? ?? []).cast<String>(),
      resources: (json['resources'] as List<dynamic>? ?? [])
          .map((item) => ResourceLink.fromJson(item as Map<String, dynamic>))
          .toList(),
      estimatedMinutes: json['estimatedMinutes'] as int? ?? 30,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}

class AppState {
  const AppState({
    required this.localeCode,
    required this.sections,
    required this.tasks,
    required this.projects,
    required this.aiPlans,
    required this.isLoaded,
  });

  final String localeCode;
  final List<AppSection> sections;
  final List<LifeTask> tasks;
  final List<LifeProject> projects;
  final List<AiGeneratedPlan> aiPlans;
  final bool isLoaded;

  factory AppState.loading() {
    return const AppState(
      localeCode: 'ar',
      sections: [],
      tasks: [],
      projects: [],
      aiPlans: [],
      isLoaded: false,
    );
  }

  AppState copyWith({
    String? localeCode,
    List<AppSection>? sections,
    List<LifeTask>? tasks,
    List<LifeProject>? projects,
    List<AiGeneratedPlan>? aiPlans,
    bool? isLoaded,
  }) {
    return AppState(
      localeCode: localeCode ?? this.localeCode,
      sections: sections ?? this.sections,
      tasks: tasks ?? this.tasks,
      projects: projects ?? this.projects,
      aiPlans: aiPlans ?? this.aiPlans,
      isLoaded: isLoaded ?? this.isLoaded,
    );
  }

  Map<String, dynamic> toJson() => {
        'localeCode': localeCode,
        'sections': sections.map((section) => section.toJson()).toList(),
        'tasks': tasks.map((task) => task.toJson()).toList(),
        'projects': projects.map((project) => project.toJson()).toList(),
        'aiPlans': aiPlans.map((plan) => plan.toJson()).toList(),
      };

  factory AppState.fromJson(Map<String, dynamic> json) {
    return AppState(
      localeCode: json['localeCode'] as String? ?? 'ar',
      sections: (json['sections'] as List<dynamic>? ?? [])
          .map((item) => AppSection.fromJson(item as Map<String, dynamic>))
          .toList(),
      tasks: (json['tasks'] as List<dynamic>? ?? [])
          .map((item) => LifeTask.fromJson(item as Map<String, dynamic>))
          .toList(),
      projects: (json['projects'] as List<dynamic>? ?? [])
          .map((item) => LifeProject.fromJson(item as Map<String, dynamic>))
          .toList(),
      aiPlans: (json['aiPlans'] as List<dynamic>? ?? [])
          .map((item) => AiGeneratedPlan.fromJson(item as Map<String, dynamic>))
          .toList(),
      isLoaded: true,
    );
  }
}
