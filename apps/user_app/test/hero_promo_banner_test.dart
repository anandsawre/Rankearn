import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpBanner(
    WidgetTester tester, {
    required Size size,
    required VoidCallback onStart,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: HeroPromoBanner(onStartLearning: onStart),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('HeroPromoBanner', () {
    for (final width in [1920.0, 1280.0, 960.0, 600.0, 420.0, 360.0, 320.0]) {
      testWidgets('renders cleanly without overflow at width ${width.toInt()}',
          (tester) async {
        await pumpBanner(
          tester,
          size: Size(width, 900),
          onStart: () {},
        );

        expect(tester.takeException(), isNull);
        final bannerSize = tester.getSize(find.byType(HeroPromoBanner));
        if (bannerSize.width < 420) {
          expect(bannerSize.height, closeTo(174.0, 0.5));
        } else {
          expect(
            bannerSize.width / bannerSize.height,
            closeTo(1520 / 556, 0.05),
          );
        }
        expect(find.text('Learn & Practice'), findsOneWidget);
        expect(find.text('Earn '), findsOneWidget);
        expect(find.text('Rewards'), findsOneWidget);
        expect(find.text('Start Learning'), findsOneWidget);
        expect(find.text('Practice'), findsOneWidget);
        expect(find.text('Tests'), findsOneWidget);
        expect(find.text('Win'), findsOneWidget);
        expect(find.text('Coins'), findsOneWidget);
        expect(find.text('Track'), findsOneWidget);
        expect(find.text('Progress'), findsOneWidget);
      });
    }

    testWidgets('guards collapsed constraints without overflow', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 1.6,
                height: 1.6,
                child: HeroPromoBanner(onStartLearning: () {}),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('Start Learning invokes callback; feature pills are decorative',
        (tester) async {
      int taps = 0;
      await pumpBanner(
        tester,
        size: const Size(1280, 720),
        onStart: () => taps++,
      );

      // Tapping decorative feature pills must not trigger onStartLearning
      await tester.tap(find.text('Practice'));
      await tester.tap(find.text('Coins'));
      await tester.tap(find.text('Progress'));
      await tester.pumpAndSettle();
      expect(taps, 0);

      // Tapping Start Learning must trigger callback once
      await tester.tap(find.text('Start Learning'));
      await tester.pumpAndSettle();
      expect(taps, 1);
    });
  });
}
