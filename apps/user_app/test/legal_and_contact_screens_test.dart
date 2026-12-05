import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/about/contact_us_screen.dart';
import 'package:user_app/features/about/privacy_policy_screen.dart';
import 'package:user_app/features/about/social_handles_screen.dart';
import 'package:user_app/features/about/terms_of_use_screen.dart';

void main() {
  for (final size in [const Size(360, 800), const Size(1280, 800)]) {
    final label = size.width < 600 ? 'mobile' : 'desktop';

    testWidgets('TermsOfUseScreen renders cleanly on $label', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(const MaterialApp(home: TermsOfUseScreen()));
      await tester.pumpAndSettle();

      expect(find.text('1. Account & Eligibility'), findsOneWidget);
      expect(find.text('10. Governing Law'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ContactUsScreen renders cleanly on $label', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(const MaterialApp(home: ContactUsScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Reach Us Anytime'), findsOneWidget);
      expect(find.text('Our Contact Details'), findsOneWidget);
      expect(find.text('support@rankearn.in'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('PrivacyPolicyScreen renders cleanly on $label', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(const MaterialApp(home: PrivacyPolicyScreen()));
      await tester.pumpAndSettle();

      expect(find.text('1. Information We Collect'), findsOneWidget);
      expect(find.text('9. Contact Us'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('SocialHandlesScreen renders cleanly on $label', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(const MaterialApp(home: SocialHandlesScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Our Official Handles'), findsOneWidget);
      expect(find.text('YouTube'), findsOneWidget);
      expect(find.text('Instagram'), findsOneWidget);
      expect(find.text('Telegram'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
