import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skillmatch_ai/features/onboarding/onboarding_screen.dart';

void main() {
  testWidgets('Onboarding shows first slide title and Get Started on last page',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: OnboardingScreen()));

    expect(find.text('AI Job Matching'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    // Swipe through all remaining pages
    for (var i = 0; i < 4; i++) {
      await tester.fling(find.byType(PageView), const Offset(-400, 0), 800);
      await tester.pumpAndSettle();
    }

    expect(find.text('GET STARTED'), findsOneWidget);
  });
}
