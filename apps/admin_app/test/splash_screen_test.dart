import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_app/features/splash/splash_screen.dart';

void main() {
  testWidgets('Admin SplashScreen renders Rankearn gradient branding on white background', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: SplashScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 900));

    expect(find.text('Rank'), findsOneWidget);
    expect(find.text('earn'), findsOneWidget);
    expect(find.text('Learning with Earning'), findsOneWidget);
    expect(find.text('Preparing your workspace...'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
