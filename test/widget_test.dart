import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:roadmap_ai/main.dart';
import 'package:roadmap_ai/providers/auth_provider.dart';
import 'package:roadmap_ai/providers/roadmap_provider.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('SkillPath Login Screen render and error validation test', (WidgetTester tester) async {
    final authProvider = AuthProvider();
    await authProvider.init();

    final roadmapProvider = RoadmapProvider();
    await roadmapProvider.init();

    // Build our app and trigger a frame.
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
          ChangeNotifierProvider<RoadmapProvider>.value(value: roadmapProvider),
        ],
        child: const SkillPathApp(),
      ),
    );

    await tester.pumpAndSettle();

    // Verify that the login screen elements render successfully
    expect(find.text('SkillPath'), findsOneWidget);
    expect(find.text('Welcome back 👋'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);

    // Tap sign in with empty fields to trigger validation errors
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    // Verify validation error messages
    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
  });
}
