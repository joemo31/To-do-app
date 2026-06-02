import 'package:flutter_test/flutter_test.dart';
import 'package:life_os/features/templates/starter_templates.dart';

void main() {
  test('starter templates include core Arabic habits and business project', () {
    final state = StarterTemplates.build();

    expect(state.localeCode, 'ar');
    expect(state.sections.map((section) => section.id), contains('religious'));
    expect(state.tasks.map((task) => task.title), contains('جيم كل يوم'));
    expect(state.tasks.map((task) => task.title), contains('حفظ قرآن كل يوم'));
    expect(state.projects.single.title, 'Launch business');
    expect(state.projects.single.branches.map((branch) => branch.title), [
      'research',
      'finances',
      'execution',
      'marketing',
    ]);
  });
}
