import 'package:automobile/app.dart';
import 'package:automobile/services/auth/auth_service.dart';
import 'package:automobile/services/storage/in_memory_db_repository.dart';
import 'package:automobile/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

AppState _createState() => AppState(
      repository: InMemoryDbRepository(),
      authService: LocalAuthService(),
    );

void main() {
  testWidgets('Advances through all onboarding slides and enters home shell', (tester) async {
    final appState = _createState();
    await tester.pumpWidget(BuyRightAutoApp(appState: appState));

    expect(find.text('Inspect Every Critical Area'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Spot Accident & Flood Signs'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Review Paperwork & History'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Score, Estimate & Report'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.text('Start New Vehicle Inspection'), findsWidgets);
  });

  testWidgets('Skip enters home shell and bottom navigation switches tabs', (tester) async {
    final appState = _createState();
    await tester.pumpWidget(BuyRightAutoApp(appState: appState));

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Start New Vehicle Inspection'), findsWidgets);
    await tester.scrollUntilVisible(find.text('Help and Support'), 200);
    expect(find.text('Help and Support'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Profile & Settings'), findsOneWidget);
    expect(find.text('Not signed in'), findsOneWidget);
  });

  testWidgets('Theme toggle switches app theme mode', (tester) async {
    final appState = _createState();
    await tester.pumpWidget(BuyRightAutoApp(appState: appState));

    expect(appState.themeMode, ThemeMode.system);
    await tester.tap(find.byIcon(Icons.dark_mode_outlined));
    await tester.pumpAndSettle();
    expect(appState.themeMode, ThemeMode.dark);
  });
}
