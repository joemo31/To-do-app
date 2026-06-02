import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../core/i18n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_keys.dart';
import '../../models/productivity_models.dart';
import '../home/app_controller.dart';
import '../planner/task_editor_sheet.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    final state = ref.watch(appControllerProvider);

    if (!state.isLoaded) {
      return Center(child: Text(text.t('loading')));
    }

    final today = DateTime.now();
    final todayKey = DateKeys.dayKey(today);
    final todayTasks = state.tasks
        .where((task) =>
            !task.archived &&
            (task.repeatCadence == RepeatCadence.daily ||
                task.dueDate == null ||
                DateKeys.isSameDay(task.dueDate!, today)))
        .toList();
    final overdueTasks = state.tasks
        .where((task) =>
            task.dueDate != null &&
            DateKeys.dayKey(task.dueDate!).compareTo(todayKey) < 0 &&
            !task.completedToday)
        .toList();
    final habits = state.tasks.where((task) => task.isHabit).toList();
    final completedToday =
        todayTasks.where((task) => task.completedToday).length;
    final completion =
        todayTasks.isEmpty ? 0 : completedToday / todayTasks.length;
    final bestStreak = habits.fold<int>(
      0,
      (best, habit) =>
          habit.currentStreak() > best ? habit.currentStreak() : best,
    );

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1040),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _DashboardHeader(
                      onQuickAdd: () => showTaskEditorSheet(context, ref),
                    ),
                    const SizedBox(height: 18),
                    _SearchBar(onTap: () => context.go('/planner')),
                    const SizedBox(height: 18),
                    _MetricGrid(
                      metrics: [
                        _MetricData(
                          label: text.t('today'),
                          value: todayTasks.length.toString(),
                          icon: Icons.today_outlined,
                          color: AppTheme.blue,
                        ),
                        _MetricData(
                          label: text.t('overdue'),
                          value: overdueTasks.length.toString(),
                          icon: Icons.warning_amber_outlined,
                          color: AppTheme.coral,
                        ),
                        _MetricData(
                          label: text.t('streaks'),
                          value: bestStreak.toString(),
                          icon: Icons.local_fire_department_outlined,
                          color: AppTheme.gold,
                        ),
                        _MetricData(
                          label: text.t('completion'),
                          value: '${(completion * 100).round()}%',
                          icon: Icons.insights_outlined,
                          color: AppTheme.mint,
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    _TodayTasks(tasks: todayTasks.take(6).toList()),
                    const SizedBox(height: 22),
                    _WeeklyChart(tasks: state.tasks),
                    const SizedBox(height: 22),
                    _SectionSummary(state: state),
                    const SizedBox(height: 22),
                    _HabitCalendar(habits: habits),
                    const SizedBox(height: 22),
                    _AiSuggestions(plans: state.aiPlans),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({required this.onQuickAdd});

  final VoidCallback onQuickAdd;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final dateLabel = MaterialLocalizations.of(context).formatFullDate(
      DateTime.now(),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(text.t('app_name'),
                  style: Theme.of(context).textTheme.displaySmall),
              const SizedBox(height: 4),
              Text(
                locale == 'ar'
                    ? 'نظامك اليومي المنظم'
                    : 'Your organized daily system',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              Text(dateLabel, style: Theme.of(context).textTheme.labelLarge),
            ],
          ),
        ),
        IconButton.filled(
          tooltip: text.t('quick_add'),
          onPressed: onQuickAdd,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.line),
        ),
        child: Row(
          children: [
            const Icon(Icons.search, color: AppTheme.slate),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text.t('search'),
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricData {
  const _MetricData({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
}

class _MetricGrid extends StatelessWidget {
  const _MetricGrid({required this.metrics});

  final List<_MetricData> metrics;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: metrics.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        mainAxisExtent: 112,
      ),
      itemBuilder: (context, index) {
        final metric = metrics[index];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: metric.color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(metric.icon, color: metric.color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(metric.value,
                          style: Theme.of(context).textTheme.titleLarge),
                      Text(
                        metric.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TodayTasks extends ConsumerWidget {
  const _TodayTasks({required this.tasks});

  final List<LifeTask> tasks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    return _Panel(
      title: text.t('today'),
      action: TextButton.icon(
        onPressed: () => context.go('/planner'),
        icon: const Icon(Icons.arrow_forward),
        label: Text(text.t('planner')),
      ),
      child: tasks.isEmpty
          ? Text(text.t('no_results'))
          : Column(
              children: [
                for (final task in tasks)
                  _TaskRow(
                    task: task,
                    localeCode: locale,
                    onChanged: () {
                      ref
                          .read(appControllerProvider.notifier)
                          .toggleTaskToday(task.id);
                    },
                  ),
              ],
            ),
    );
  }
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({
    required this.task,
    required this.localeCode,
    required this.onChanged,
  });

  final LifeTask task;
  final String localeCode;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Checkbox(
            value: task.completedToday,
            onChanged: (_) => onChanged(),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.displayTitle(localeCode),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        decoration: task.completedToday
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                ),
                if (task.notes.isNotEmpty)
                  Text(
                    task.notes,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          if (task.isHabit)
            _TinyBadge(
              icon: Icons.local_fire_department,
              label: task.currentStreak().toString(),
              color: AppTheme.gold,
            ),
        ],
      ),
    );
  }
}

class _WeeklyChart extends StatelessWidget {
  const _WeeklyChart({required this.tasks});

  final List<LifeTask> tasks;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final now = DateTime.now();
    final values = [
      for (var index = 6; index >= 0; index -= 1)
        tasks
            .where(
                (task) => task.completedOn(now.subtract(Duration(days: index))))
            .length,
    ];
    final maxValue =
        values.fold<int>(1, (max, value) => value > max ? value : max);

    return _Panel(
      title: text.t('weekly_focus'),
      child: SizedBox(
        height: 180,
        child: BarChart(
          BarChartData(
            maxY: maxValue + 1,
            gridData: const FlGridData(show: false),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              topTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              leftTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    final day = now.subtract(Duration(days: 6 - value.toInt()));
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text('${day.day}'),
                    );
                  },
                ),
              ),
            ),
            barGroups: [
              for (var index = 0; index < values.length; index += 1)
                BarChartGroupData(
                  x: index,
                  barRods: [
                    BarChartRodData(
                      toY: values[index].toDouble(),
                      color: index == values.length - 1
                          ? AppTheme.mint
                          : AppTheme.blue.withOpacity(0.45),
                      width: 18,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionSummary extends StatelessWidget {
  const _SectionSummary({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return _Panel(
      title: text.t('section_summary'),
      child: SizedBox(
        height: 112,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: state.sections.length,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (context, index) {
            final section = state.sections[index];
            final tasks = state.tasks
                .where((task) => task.sectionId == section.id)
                .toList();
            final complete =
                tasks.where((task) => task.completedToday).length.toDouble();
            final ratio = tasks.isEmpty ? 0.0 : complete / tasks.length;
            final color = Color(section.colorHex);
            return Container(
              width: 180,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.folder_outlined, color: color),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          section.title(state.localeCode),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  LinearProgressIndicator(
                    value: ratio,
                    backgroundColor: AppTheme.line,
                    color: color,
                    minHeight: 7,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 8),
                  Text('${(ratio * 100).round()}%'),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _HabitCalendar extends StatelessWidget {
  const _HabitCalendar({required this.habits});

  final List<LifeTask> habits;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final now = DateTime.now();
    return _Panel(
      title: text.t('habit_calendar'),
      child: TableCalendar<LifeTask>(
        firstDay: DateTime.utc(now.year, now.month - 3, 1),
        lastDay: DateTime.utc(now.year, now.month + 3, 31),
        focusedDay: now,
        rowHeight: 42,
        headerStyle: const HeaderStyle(
          formatButtonVisible: false,
          titleCentered: true,
        ),
        daysOfWeekHeight: 28,
        availableGestures: AvailableGestures.horizontalSwipe,
        eventLoader: (date) {
          return habits.where((habit) => habit.completedOn(date)).toList();
        },
        calendarStyle: CalendarStyle(
          markerDecoration: const BoxDecoration(
            color: AppTheme.mint,
            shape: BoxShape.circle,
          ),
          todayDecoration: BoxDecoration(
            color: AppTheme.blue.withOpacity(0.15),
            shape: BoxShape.circle,
          ),
          selectedDecoration: const BoxDecoration(
            color: AppTheme.mint,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

class _AiSuggestions extends StatelessWidget {
  const _AiSuggestions({required this.plans});

  final List<AiGeneratedPlan> plans;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return _Panel(
      title: text.t('ai_suggestions'),
      action: TextButton.icon(
        onPressed: () => context.go('/ai'),
        icon: const Icon(Icons.auto_awesome),
        label: Text(text.t('generate_plan')),
      ),
      child: plans.isEmpty
          ? Text(text.t('local_ai_notice'))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final plan in plans.take(2))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.auto_awesome, color: AppTheme.mint),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                plan.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                plan.summary,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.title,
    required this.child,
    this.action,
  });

  final String title;
  final Widget child;
  final Widget? action;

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
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                if (action != null) action!,
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _TinyBadge extends StatelessWidget {
  const _TinyBadge({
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
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(color: color, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
