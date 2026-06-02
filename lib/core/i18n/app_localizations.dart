import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static const supportedLocales = [
    Locale('ar'),
    Locale('en'),
  ];

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static final Map<String, Map<String, String>> _values = {
    'en': {
      'app_name': 'Life OS',
      'dashboard': 'Dashboard',
      'planner': 'Planner',
      'projects': 'Projects',
      'ai': 'AI Coach',
      'settings': 'Settings',
      'login': 'Log in',
      'signup': 'Sign up',
      'logout': 'Log out',
      'account': 'Account',
      'name': 'Name',
      'email': 'Email',
      'password': 'Password',
      'create_account': 'Create account',
      'welcome_back': 'Welcome back',
      'auth_subtitle':
          'Your private command center for tasks, habits, projects, and AI planning.',
      'switch_to_signup': 'Create a new account',
      'switch_to_login': 'Already have an account',
      'today': 'Today',
      'overdue': 'Overdue',
      'habits': 'Habits',
      'streaks': 'Streaks',
      'sections': 'Sections',
      'section_summary': 'Section summary',
      'project_progress': 'Project progress',
      'ai_suggestions': 'AI suggestions',
      'quick_add': 'Quick add',
      'add_task': 'Add task',
      'task_name': 'Task name',
      'tasks': 'tasks',
      'edit': 'Edit',
      'delete': 'Delete',
      'edit_task': 'Edit task',
      'edit_project': 'Edit project',
      'delete_task': 'Delete task',
      'delete_project': 'Delete project',
      'confirm_delete': 'Confirm delete',
      'delete_warning': 'This cannot be undone.',
      'project_name': 'Project name',
      'description': 'Description',
      'signed_in_as': 'Signed in as',
      'notes': 'Notes',
      'save': 'Save',
      'cancel': 'Cancel',
      'all': 'All',
      'done': 'Done',
      'remaining': 'Remaining',
      'completion': 'Completion',
      'weekly_focus': 'Weekly focus',
      'habit_calendar': 'Habit calendar',
      'search': 'Search tasks, notes, projects, resources',
      'generate_plan': 'Generate plan',
      'describe_goal': 'Describe a task, habit, project, or life goal',
      'ai_input_hint': 'Example: Learn a new language in 90 days',
      'recommended_plan': 'Recommended plan',
      'resources': 'Resources',
      'schedule': 'Schedule',
      'recommended_habits': 'Recommended habits',
      'add_to_planner': 'Add to planner',
      'language': 'Language',
      'arabic': 'Arabic',
      'english': 'English',
      'security': 'Security',
      'local_secure_storage': 'Local secure storage',
      'cloud_sync_ready': 'Cloud sync ready',
      'backup_restore': 'Backup and restore',
      'notifications': 'Notifications',
      'smart_reminders': 'Smart reminders',
      'morning_review': 'Morning review',
      'bedtime_review': 'Bedtime review',
      'starter_templates': 'Starter templates',
      'progress_reports': 'Progress reports',
      'no_results': 'No results yet',
      'write_goal_first': 'Write a goal first',
      'loading': 'Loading your system',
      'local_ai_notice':
          'Offline assistant is active. Connect a backend later for live search.',
      'api_key': 'AI API key',
      'api_key_hint': 'Stored securely on device',
      'save_key': 'Save key',
      'clear_key': 'Clear key',
      'private_by_design': 'Private by design',
      'backup_ready': 'Backup ready',
      'sync_ready': 'Supabase sync ready',
    },
    'ar': {
      'app_name': 'لايف OS',
      'dashboard': 'الرئيسية',
      'planner': 'المهام',
      'projects': 'المشاريع',
      'ai': 'المساعد الذكي',
      'settings': 'الإعدادات',
      'login': 'تسجيل الدخول',
      'signup': 'إنشاء حساب',
      'logout': 'تسجيل الخروج',
      'account': 'الحساب',
      'name': 'الاسم',
      'email': 'البريد الإلكتروني',
      'password': 'كلمة المرور',
      'create_account': 'إنشاء الحساب',
      'welcome_back': 'مرحبًا بعودتك',
      'auth_subtitle': 'مركزك الخاص للمهام والعادات والمشاريع والتخطيط الذكي.',
      'switch_to_signup': 'إنشاء حساب جديد',
      'switch_to_login': 'لديك حساب بالفعل',
      'today': 'اليوم',
      'overdue': 'متأخر',
      'habits': 'العادات',
      'streaks': 'الاستمرارية',
      'sections': 'الأقسام',
      'section_summary': 'ملخص الأقسام',
      'project_progress': 'تقدم المشاريع',
      'ai_suggestions': 'اقتراحات ذكية',
      'quick_add': 'إضافة سريعة',
      'add_task': 'إضافة مهمة',
      'task_name': 'اسم المهمة',
      'tasks': 'مهام',
      'edit': 'تعديل',
      'delete': 'حذف',
      'edit_task': 'تعديل المهمة',
      'edit_project': 'تعديل المشروع',
      'delete_task': 'حذف المهمة',
      'delete_project': 'حذف المشروع',
      'confirm_delete': 'تأكيد الحذف',
      'delete_warning': 'لا يمكن التراجع عن هذا الإجراء.',
      'project_name': 'اسم المشروع',
      'description': 'الوصف',
      'signed_in_as': 'مسجل الدخول باسم',
      'notes': 'ملاحظات',
      'save': 'حفظ',
      'cancel': 'إلغاء',
      'all': 'الكل',
      'done': 'تم',
      'remaining': 'متبقي',
      'completion': 'نسبة الإنجاز',
      'weekly_focus': 'تركيز الأسبوع',
      'habit_calendar': 'تقويم العادات',
      'search': 'ابحث في المهام والملاحظات والمشاريع والموارد',
      'generate_plan': 'إنشاء خطة',
      'describe_goal': 'اكتب مهمة أو عادة أو مشروع أو هدف حياتي',
      'ai_input_hint': 'مثال: تعلم لغة جديدة خلال 90 يومًا',
      'recommended_plan': 'الخطة المقترحة',
      'resources': 'الموارد',
      'schedule': 'الجدول',
      'recommended_habits': 'عادات مقترحة',
      'add_to_planner': 'إضافة للخطة',
      'language': 'اللغة',
      'arabic': 'العربية',
      'english': 'English',
      'security': 'الأمان',
      'local_secure_storage': 'تخزين آمن محليًا',
      'cloud_sync_ready': 'جاهز للمزامنة السحابية',
      'backup_restore': 'نسخ احتياطي واستعادة',
      'notifications': 'التنبيهات',
      'smart_reminders': 'تنبيهات ذكية',
      'morning_review': 'مراجعة الصباح',
      'bedtime_review': 'مراجعة قبل النوم',
      'starter_templates': 'قوالب البداية',
      'progress_reports': 'تقارير التقدم',
      'no_results': 'لا توجد نتائج بعد',
      'write_goal_first': 'اكتب الهدف أولًا',
      'loading': 'جاري تجهيز نظامك',
      'local_ai_notice':
          'المساعد المحلي يعمل الآن. اربط الخادم لاحقًا للبحث الحي.',
      'api_key': 'مفتاح الذكاء الاصطناعي',
      'api_key_hint': 'يُحفظ بأمان على الجهاز',
      'save_key': 'حفظ المفتاح',
      'clear_key': 'مسح المفتاح',
      'private_by_design': 'خصوصية من البداية',
      'backup_ready': 'جاهز للنسخ الاحتياطي',
      'sync_ready': 'جاهز للمزامنة مع Supabase',
    },
  };

  String t(String key) {
    return _values[locale.languageCode]?[key] ?? _values['en']![key] ?? key;
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return AppLocalizations.supportedLocales
        .any((supported) => supported.languageCode == locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(AppLocalizations(locale));
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
