import '../../core/theme/app_theme.dart';
import '../../core/utils/date_keys.dart';
import '../../models/productivity_models.dart';

class StarterTemplates {
  static AppState build() {
    final today = DateTime.now();
    final sections = <AppSection>[
      const AppSection(
        id: 'health',
        titleEn: 'Health',
        titleAr: 'الصحة',
        icon: 'fitness_center',
        colorHex: 0xFF0F9F8E,
        orderIndex: 0,
      ),
      const AppSection(
        id: 'religious',
        titleEn: 'Religious',
        titleAr: 'الدين',
        icon: 'auto_stories',
        colorHex: 0xFFD99A21,
        orderIndex: 1,
      ),
      const AppSection(
        id: 'learning',
        titleEn: 'Learning',
        titleAr: 'التعلم',
        icon: 'school',
        colorHex: 0xFF2563EB,
        orderIndex: 2,
      ),
      const AppSection(
        id: 'business',
        titleEn: 'Business',
        titleAr: 'البزنس',
        icon: 'business_center',
        colorHex: 0xFFE85D5D,
        orderIndex: 3,
      ),
      const AppSection(
        id: 'family',
        titleEn: 'Family',
        titleAr: 'العائلة',
        icon: 'family_restroom',
        colorHex: 0xFF7C3AED,
        orderIndex: 4,
      ),
      const AppSection(
        id: 'charity',
        titleEn: 'Charity',
        titleAr: 'الصدقة',
        icon: 'volunteer_activism',
        colorHex: 0xFF16A34A,
        orderIndex: 5,
      ),
      const AppSection(
        id: 'finance',
        titleEn: 'Finance',
        titleAr: 'المال',
        icon: 'account_balance_wallet',
        colorHex: 0xFF0891B2,
        orderIndex: 6,
      ),
      const AppSection(
        id: 'growth',
        titleEn: 'Personal Growth',
        titleAr: 'تطوير النفس',
        icon: 'psychology',
        colorHex: 0xFFDB2777,
        orderIndex: 7,
      ),
    ];

    final tasks = <LifeTask>[
      ..._dailyHabits(
        sectionId: 'health',
        titles: const [
          'جيم كل يوم',
          'أكل صحي كل يوم',
          'صيام اتنين وخميس',
          'وضوء ٢٤ ساعة',
          'نظافة شخصية',
          'استحمام مرتين يوميًا',
          'غسل الأسنان',
          'النوم مبكر',
          'الاستيقاظ مبكر',
          'عدم استخدام الهاتف إلا للضرورة',
        ],
        completedDates: _lastCompletedDays(today, 5),
      ),
      ..._dailyHabits(
        sectionId: 'religious',
        titles: const [
          'حفظ قرآن كل يوم',
          'قراءة يومية',
          'أذكار الصباح والمساء',
          'أذكار الطعام والشراب والنوم',
          'السنن',
          'الضحى',
          'قيام الليل',
          'الوتر',
          'الصلاة في وقتها',
          'ذكر الله دائمًا',
          'ورد يومي',
          '1000 استغفار',
          '1000 تسبيح',
          '1000 لا إله إلا الله وحده لا شريك له له الملك وله الحمد وهو على كل شيء قدير',
          '1000 صلاة على النبي',
          'لمدة 90 يوم التزام',
          'صيام 240 يوم احتسابًا',
          'صدقة دائمًا',
        ],
        completedDates: _lastCompletedDays(today, 3),
      ),
      ..._dailyHabits(
        sectionId: 'learning',
        titles: const [
          'قراءة كل يوم',
          'مذاكرة وتطوير',
          'تعلم لغة جديدة',
          'تعلم مهارة جديدة',
          'سماع دروس',
        ],
        completedDates: _lastCompletedDays(today, 4),
      ),
      _habit('family-parents', 'family', 'أكلم والدي كل يوم',
          completedDates: _lastCompletedDays(today, 6)),
      ..._dailyHabits(
        sectionId: 'growth',
        titles: const [
          'ترك الكلام الفارغ',
          'مجاهدة النفس',
          'عدم السب',
          'عدم المزاح الكثير',
          'محاسبة النفس يوميًا',
          'فعل عكس ما تأمر به النفس والهوى',
        ],
        completedDates: _lastCompletedDays(today, 2),
      ),
      LifeTask(
        id: 'business-real-business',
        sectionId: 'business',
        title: 'البدء في مشروع فعلي كبزنس',
        kind: TaskKind.plan,
        priority: TaskPriority.high,
        repeatCadence: RepeatCadence.weekly,
        estimatedMinutes: 90,
        dueDate: today.add(const Duration(days: 30)),
        steps: const [
          PlanStep(id: 'biz-step-1', title: 'اختيار فكرة واحدة قابلة للبيع'),
          PlanStep(id: 'biz-step-2', title: 'بحث 20 منافسًا'),
          PlanStep(id: 'biz-step-3', title: 'كتابة عرض أولي وسعر'),
          PlanStep(id: 'biz-step-4', title: 'التحدث مع 10 عملاء محتملين'),
          PlanStep(id: 'biz-step-5', title: 'إطلاق تجربة بيع صغيرة'),
        ],
        resources: const [
          ResourceLink(
            title: 'Y Combinator Startup Library',
            url: 'https://www.ycombinator.com/library',
            type: ResourceType.course,
          ),
        ],
      ),
      const LifeTask(
        id: 'finance-invest',
        sectionId: 'finance',
        title: 'استثمار المال',
        kind: TaskKind.plan,
        priority: TaskPriority.high,
        estimatedMinutes: 45,
        steps: [
          PlanStep(id: 'fin-step-1', title: 'تحديد الهدف والمخاطرة المقبولة'),
          PlanStep(id: 'fin-step-2', title: 'بناء صندوق طوارئ'),
          PlanStep(id: 'fin-step-3', title: 'تعلم أساسيات التنويع'),
          PlanStep(id: 'fin-step-4', title: 'متابعة شهرية بدون اندفاع'),
        ],
      ),
      const LifeTask(
        id: 'charity-education',
        sectionId: 'charity',
        title: 'مشروع خيري للتعليم أو ديني',
        kind: TaskKind.plan,
        priority: TaskPriority.medium,
        estimatedMinutes: 60,
        steps: [
          PlanStep(id: 'charity-step-1', title: 'اختيار الفئة المستفيدة'),
          PlanStep(id: 'charity-step-2', title: 'تحديد محتوى أو خدمة صغيرة'),
          PlanStep(id: 'charity-step-3', title: 'تجربة أسبوعين مع قياس الأثر'),
        ],
      ),
    ];

    return AppState(
      localeCode: 'ar',
      sections: sections,
      tasks: tasks,
      projects: [_launchBusinessProject(today)],
      aiPlans: const [],
      isLoaded: true,
    );
  }

  static List<LifeTask> _dailyHabits({
    required String sectionId,
    required List<String> titles,
    required List<String> completedDates,
  }) {
    return [
      for (final title in titles)
        _habit(_slug(sectionId, title), sectionId, title,
            completedDates: completedDates),
    ];
  }

  static LifeTask _habit(
    String id,
    String sectionId,
    String title, {
    List<String> completedDates = const [],
  }) {
    return LifeTask(
      id: id,
      sectionId: sectionId,
      title: title,
      kind: TaskKind.habit,
      repeatCadence: RepeatCadence.daily,
      estimatedMinutes: 20,
      completedDates: completedDates,
      createdAt: DateTime.now(),
    );
  }

  static LifeProject _launchBusinessProject(DateTime today) {
    return LifeProject(
      id: 'project-launch-business',
      sectionId: 'business',
      title: 'Launch business',
      description: 'مشروع منظم بفروع للبحث والمال والتنفيذ والتسويق.',
      dueDate: today.add(const Duration(days: 90)),
      branches: [
        ProjectBranch(
          id: 'branch-research',
          title: 'research',
          tasks: [
            _projectTask('research-1', 'business', 'تحديد العميل المثالي'),
            _projectTask('research-2', 'business', 'تحليل 20 منافسًا'),
            _projectTask('research-3', 'business', 'مقابلة 10 عملاء محتملين'),
          ],
        ),
        ProjectBranch(
          id: 'branch-finances',
          title: 'finances',
          tasks: [
            _projectTask('finance-1', 'business', 'حساب تكلفة التشغيل'),
            _projectTask('finance-2', 'business', 'تحديد سعر العرض'),
            _projectTask('finance-3', 'business', 'خطة دخل ومصاريف 90 يومًا'),
          ],
        ),
        ProjectBranch(
          id: 'branch-execution',
          title: 'execution',
          tasks: [
            _projectTask('execution-1', 'business', 'بناء نسخة أولية'),
            _projectTask('execution-2', 'business', 'تجربة بيع صغيرة'),
            _projectTask('execution-3', 'business', 'قياس النتائج والتحسين'),
          ],
        ),
        ProjectBranch(
          id: 'branch-marketing',
          title: 'marketing',
          tasks: [
            _projectTask('marketing-1', 'business', 'كتابة الرسالة التسويقية'),
            _projectTask('marketing-2', 'business', 'اختيار قناة جذب واحدة'),
            _projectTask('marketing-3', 'business', 'نشر 10 محتويات مفيدة'),
          ],
        ),
      ],
    );
  }

  static LifeTask _projectTask(String id, String sectionId, String title) {
    return LifeTask(
      id: id,
      sectionId: sectionId,
      title: title,
      kind: TaskKind.projectTask,
      priority: TaskPriority.medium,
      estimatedMinutes: 45,
      steps: const [],
      createdAt: DateTime.now(),
    );
  }

  static List<String> _lastCompletedDays(DateTime today, int length) {
    return [
      for (var index = 0; index < length; index += 1)
        DateKeys.dayKey(today.subtract(Duration(days: index))),
    ];
  }

  static String _slug(String sectionId, String value) {
    final hash = value.runes.fold<int>(17, (sum, rune) => sum * 31 + rune);
    return '$sectionId-${hash.abs()}';
  }

  static int sectionColor(AppSection section) {
    if (section.colorHex == 0) return AppTheme.mint.value;
    return section.colorHex;
  }
}
