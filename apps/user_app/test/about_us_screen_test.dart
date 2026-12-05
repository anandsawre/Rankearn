import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/about/about_us_screen.dart';

void main() {
  testWidgets('AboutUsScreen renders all reference sections cleanly on mobile', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: AboutUsScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('About Us'), findsOneWidget);
    expect(find.text('What We Do?'), findsOneWidget);
    expect(find.text('Our Key Features'), findsOneWidget);
    expect(find.text('Our Mission'), findsOneWidget);
    expect(find.text('Our Vision'), findsOneWidget);
    expect(find.text('Our Commitment'), findsOneWidget);
    expect(find.text('Learn Smarter  •  Practice Better  •  Earn Real Rewards'), findsOneWidget);
    final err = tester.takeException();
    expect(err, isNull, reason: err?.toString());
  });

  testWidgets('AboutUsScreen renders cleanly on desktop without overflow', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: AboutUsScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('About Us'), findsOneWidget);
    expect(find.text('Our Key Features'), findsOneWidget);
    final err = tester.takeException();
    expect(err, isNull, reason: err?.toString());
  });
}
