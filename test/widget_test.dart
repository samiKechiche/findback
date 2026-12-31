// App smoke test for FindBack.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:findback/main.dart';

void main() {
  testWidgets('App launches and shows login screen when unauthenticated', (
    WidgetTester tester,
  ) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const FindBackApp());

    // Wait for the auth state to settle (splash -> login)
    await tester.pumpAndSettle();

    // Verify that the login screen is shown (unauthenticated state).
    // Check for the AppBar title "Login" and the welcome text
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.byType(AppBar), findsOneWidget);
  });

  testWidgets('Navigate to register screen', (WidgetTester tester) async {
    await tester.pumpWidget(const FindBackApp());

    // Wait for the auth state to settle (splash -> login)
    await tester.pumpAndSettle();

    // Tap the register link (the button at the bottom)
    await tester.tap(find.text('Register').last);
    await tester.pumpAndSettle();

    // Verify register screen is shown
    expect(find.text('Create an account'), findsOneWidget);
    expect(find.byType(AppBar), findsOneWidget);

    // Go back to login
    await tester.tap(find.text('Login').last);
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
  });
}
