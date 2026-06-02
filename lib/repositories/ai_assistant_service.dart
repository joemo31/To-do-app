import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

import '../models/productivity_models.dart';

final aiAssistantProvider = Provider<AiAssistantService>(
  (ref) => AiAssistantService(),
);

class AiAssistantService {
  AiAssistantService({
    http.Client? client,
    String endpoint = const String.fromEnvironment('AI_ASSISTANT_ENDPOINT'),
  })  : _client = client ?? http.Client(),
        _endpoint = endpoint;

  final http.Client _client;
  final String _endpoint;
  final _uuid = const Uuid();

  Future<AiGeneratedPlan> generatePlan({
    required String goal,
    required String localeCode,
    String? apiKey,
  }) async {
    if (_endpoint.isNotEmpty && apiKey != null && apiKey.trim().isNotEmpty) {
      final remote = await _tryRemotePlan(goal, localeCode, apiKey);
      if (remote != null) return remote;
    }

    return _localPlan(goal, localeCode);
  }

  Future<AiGeneratedPlan?> _tryRemotePlan(
    String goal,
    String localeCode,
    String apiKey,
  ) async {
    try {
      final response = await _client
          .post(
            Uri.parse(_endpoint),
            headers: {
              'content-type': 'application/json',
              'authorization': 'Bearer $apiKey',
            },
            body: jsonEncode({
              'goal': goal,
              'locale': localeCode,
              'product': 'life_os',
            }),
          )
          .timeout(const Duration(seconds: 12));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return null;
      }

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      return AiGeneratedPlan.fromJson(body);
    } catch (_) {
      return null;
    }
  }

  AiGeneratedPlan _localPlan(String goal, String localeCode) {
    final isArabic = localeCode == 'ar';
    final lowerGoal = goal.toLowerCase();
    final isLanguage = lowerGoal.contains('language') ||
        goal.contains('لغة') ||
        goal.contains('انجليزي') ||
        goal.contains('إنجليزي');
    final isBusiness = lowerGoal.contains('business') ||
        lowerGoal.contains('startup') ||
        goal.contains('مشروع') ||
        goal.contains('بزنس');

    if (isBusiness) {
      return AiGeneratedPlan(
        id: _uuid.v4(),
        title: goal,
        summary: isArabic
            ? 'خطة تنفيذ عملية تبدأ بتحديد عرض واضح، بحث سوق سريع، نموذج مالي بسيط، ثم تجربة بيع صغيرة قبل التوسع.'
            : 'A practical execution plan: define an offer, research the market, model finances, and validate with a small sales test before scaling.',
        roadmap: isArabic
            ? const [
                'حدد المشكلة والعميل المثالي في صفحة واحدة.',
                'اجمع 20 منافسًا وسجل الأسعار ونقاط القوة والضعف.',
                'ابن عرضًا أوليًا وخطة تكلفة وإيراد لمدة 90 يومًا.',
                'تحدث مع 10 عملاء محتملين قبل بناء المنتج كاملًا.',
                'أطلق تجربة بيع صغيرة، ثم قس التحويل والربح والوقت.',
              ]
            : const [
                'Define the problem and ideal customer in one page.',
                'Map 20 competitors, pricing, strengths, and gaps.',
                'Draft a 90-day cost, revenue, and offer model.',
                'Interview 10 target customers before building fully.',
                'Launch a small sales test and measure conversion, profit, and time.',
              ],
        schedule: isArabic
            ? const [
                'الأسبوع 1: بحث السوق والمنافسين.',
                'الأسبوع 2: نموذج العرض والتسعير.',
                'الأسبوع 3: مقابلات العملاء وتجهيز صفحة بيع بسيطة.',
                'الأسبوع 4: أول تجربة بيع وتحليل النتائج.',
              ]
            : const [
                'Week 1: market and competitor research.',
                'Week 2: offer and pricing model.',
                'Week 3: customer interviews and simple sales page.',
                'Week 4: first sales test and results review.',
              ],
        recommendedHabits: isArabic
            ? const [
                '60 دقيقة عمل عميق يوميًا',
                'مكالمة أو رسالة لعميل محتمل يوميًا',
                'مراجعة أرقام المشروع كل مساء',
              ]
            : const [
                '60 minutes of deep work daily',
                'One customer outreach daily',
                'Review project metrics every evening',
              ],
        resources: const [
          ResourceLink(
            title: 'Y Combinator Startup Library',
            url: 'https://www.ycombinator.com/library',
            type: ResourceType.course,
            description: 'Startup fundamentals and tactical founder advice.',
          ),
          ResourceLink(
            title: 'Google Primer',
            url: 'https://www.yourprimer.com/',
            type: ResourceType.course,
            description: 'Short lessons on marketing, business, and sales.',
          ),
          ResourceLink(
            title: 'Harvard Business Review Entrepreneurship',
            url: 'https://hbr.org/topic/subject/entrepreneurship',
            type: ResourceType.article,
            description: 'Business strategy and execution articles.',
          ),
          ResourceLink(
            title: 'Startup School YouTube',
            url: 'https://www.youtube.com/@ycombinator',
            type: ResourceType.video,
            description: 'Founder lectures and tactical startup videos.',
          ),
        ],
        estimatedMinutes: 60,
        createdAt: DateTime.now(),
      );
    }

    if (isLanguage) {
      return AiGeneratedPlan(
        id: _uuid.v4(),
        title: goal,
        summary: isArabic
            ? 'أفضل خطة للغة هي ممارسة يومية قصيرة لكنها ثابتة: مدخلات مفهومة، كلمات قليلة، نطق، ومحادثة مبكرة.'
            : 'The best language plan is short daily consistency: comprehensible input, small vocabulary sets, pronunciation, and early speaking.',
        roadmap: isArabic
            ? const [
                'اختر لغة وسببًا واضحًا وهدفًا قابلًا للقياس.',
                'احفظ 20 كلمة وجملة عملية يوميًا بدل قوائم ضخمة.',
                'استمع 20 دقيقة لمحتوى سهل ومكرر.',
                'اكتب 5 جمل يوميًا وصححها بمساعد ذكي أو مدرس.',
                'ابدأ محادثة قصيرة مرتين أسبوعيًا من الأسبوع الثاني.',
              ]
            : const [
                'Choose one language, a clear why, and a measurable target.',
                'Learn 20 practical words and phrases daily.',
                'Listen to 20 minutes of easy repeated input.',
                'Write 5 sentences daily and correct them with AI or a tutor.',
                'Start short conversations twice weekly from week two.',
              ],
        schedule: isArabic
            ? const [
                'صباحًا: 15 دقيقة كلمات وجمل.',
                'بعد الظهر: 20 دقيقة استماع.',
                'مساءً: 10 دقائق كتابة ومراجعة.',
                'مرتين أسبوعيًا: محادثة 20 دقيقة.',
              ]
            : const [
                'Morning: 15 minutes vocabulary and phrases.',
                'Afternoon: 20 minutes listening.',
                'Evening: 10 minutes writing and review.',
                'Twice weekly: 20-minute conversation.',
              ],
        recommendedHabits: isArabic
            ? const [
                'مراجعة كلمات كل صباح',
                'استماع يومي أثناء المشي',
                'محادثة قصيرة أسبوعيًا',
              ]
            : const [
                'Morning vocabulary review',
                'Daily walking-listening session',
                'Weekly short speaking session',
              ],
        resources: const [
          ResourceLink(
            title: 'Coursera Language Learning',
            url: 'https://www.coursera.org/courses?query=language%20learning',
            type: ResourceType.course,
            description: 'Structured language and learning-method courses.',
          ),
          ResourceLink(
            title: 'BBC Languages Archive',
            url: 'https://www.bbc.co.uk/languages/',
            type: ResourceType.article,
            description: 'Beginner-friendly language materials.',
          ),
          ResourceLink(
            title: 'Easy Languages YouTube',
            url: 'https://www.youtube.com/@EasyLanguages',
            type: ResourceType.video,
            description: 'Street interviews with subtitles.',
          ),
          ResourceLink(
            title: 'Anki',
            url: 'https://apps.ankiweb.net/',
            type: ResourceType.tool,
            description: 'Spaced repetition flashcards.',
          ),
        ],
        estimatedMinutes: 45,
        createdAt: DateTime.now(),
      );
    }

    return AiGeneratedPlan(
      id: _uuid.v4(),
      title: goal,
      summary: isArabic
          ? 'قسّم الهدف إلى نتيجة واضحة، خطوات صغيرة، وقت ثابت، ومراجعة أسبوعية تمنع التشتت.'
          : 'Turn the goal into a clear outcome, small actions, fixed time blocks, and a weekly review that prevents drift.',
      roadmap: isArabic
          ? const [
              'اكتب النتيجة النهائية ومعيار النجاح.',
              'قسّم الهدف إلى 5 إلى 7 خطوات قابلة للتنفيذ.',
              'ضع موعدًا ثابتًا يوميًا أو أسبوعيًا.',
              'احذف العوائق المتكررة قبل بدء التنفيذ.',
              'راجع التقدم أسبوعيًا وعدّل الخطة بدون جلد الذات.',
            ]
          : const [
              'Write the desired outcome and success metric.',
              'Break the goal into 5 to 7 executable steps.',
              'Assign a fixed daily or weekly time block.',
              'Remove recurring blockers before execution.',
              'Review progress weekly and adjust without self-judgment.',
            ],
      schedule: isArabic
          ? const [
              'اليوم 1: تعريف الهدف والخطوات.',
              'الأيام 2-6: تنفيذ خطوة صغيرة يوميًا.',
              'اليوم 7: مراجعة، قياس، وتعديل.',
            ]
          : const [
              'Day 1: define the goal and steps.',
              'Days 2-6: execute one small step daily.',
              'Day 7: review, measure, and adjust.',
            ],
      recommendedHabits: isArabic
          ? const [
              'تخطيط 10 دقائق صباحًا',
              'جلسة تركيز واحدة بلا هاتف',
              'مراجعة قصيرة قبل النوم',
            ]
          : const [
              '10-minute morning planning',
              'One phone-free focus block',
              'Short bedtime review',
            ],
      resources: const [
        ResourceLink(
          title: 'Google Skillshop',
          url: 'https://skillshop.withgoogle.com/',
          type: ResourceType.course,
          description: 'Practical digital skills and planning courses.',
        ),
        ResourceLink(
          title: 'MIT OpenCourseWare',
          url: 'https://ocw.mit.edu/',
          type: ResourceType.course,
          description: 'High-quality free learning materials.',
        ),
        ResourceLink(
          title: 'Ali Abdaal Productivity',
          url: 'https://www.youtube.com/@aliabdaal',
          type: ResourceType.video,
          description: 'Productivity systems and habit videos.',
        ),
      ],
      estimatedMinutes: 30,
      createdAt: DateTime.now(),
    );
  }
}
