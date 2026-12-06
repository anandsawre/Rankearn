import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:design_system/design_system.dart';
import 'package:admin_app/features/ai_creator/dialogs/test_preview_dialog.dart';
import 'package:admin_app/features/ai_creator/models/ai_test_item.dart';

void main() {
  final sampleTest = AiGeneratedTestItem(
    id: 'test-1',
    rowNumber: 1,
    title: 'Sample Polity Mock',
    subtitle: 'Polity • 15 min',
    subject: AiTestSubject.values.first,
    questionCount: 1,
    durationMinutes: 15,
    difficulty: AiTestDifficulty.medium,
    status: AiTestStatus.draft,
    createdOn: DateTime(2026, 12, 1),
    icon: Icons.quiz_rounded,
    iconBgColor: const Color(0xFFEEF2FF),
    iconColor: const Color(0xFF4F46E5),
    questions: const [
      AiTestQuestion(
        id: 'q-1',
        questionNumber: 1,
        questionText: 'Who is the guardian of the Indian Constitution?',
        options: ['Parliament', 'Supreme Court', 'President', 'Prime Minister'],
        correctOptionIndex: 1,
        explanation: 'The Supreme Court is the final interpreter and guardian.',
        subject: 'Polity',
        difficulty: 'Medium',
      ),
    ],
  );

  for (final size in [const Size(1280, 800), const Size(390, 844)]) {
    final label = size.width < 600 ? 'mobile' : 'desktop';

    testWidgets('TestPreviewDialog opens via AppModalDialog.show on $label without crashing', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => AppModalDialog.show(
                  context: context,
                  builder: (_) => TestPreviewDialog(
                    test: sampleTest,
                    onPublish: (_) {},
                    onExport: () {},
                  ),
                ),
                child: const Text('Edit Test'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Edit Test'));
      await tester.pumpAndSettle();

      expect(find.text('Sample Polity Mock'), findsOneWidget);
      expect(find.text('Who is the guardian of the Indian Constitution?'), findsOneWidget);
      expect(find.text('Publish Test'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
