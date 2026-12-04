import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:car_care/screens/onboarding_screen.dart';
import 'package:car_care/state/app_state.dart';
import 'package:car_care/theme/app_theme.dart';
import 'package:car_care/widgets/bottom_nav_shell.dart';

Widget _wrap(Widget child, SharedPreferences prefs) {
  return ChangeNotifierProvider(
    create: (_) => AppState(preferences: prefs),
    child: MaterialApp(theme: AppTheme.dark, home: child),
  );
}

/// The bar is icon-only (no visible text label), so tabs are targeted by
/// their accessible Semantics label instead of find.text().
Finder _navTab(String label) => find.byWidgetPredicate(
  (w) => w is Semantics && w.properties.label == label,
);

void main() {
  testWidgets('bottom nav shows exactly five accessible destinations', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'app_language': 'en'});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(_wrap(const BottomNavShell(), prefs));
    await tester.pumpAndSettle();

    expect(_navTab('Home'), findsOneWidget);
    expect(_navTab('Search'), findsOneWidget);
    expect(_navTab('Garage'), findsOneWidget);
    expect(_navTab('Insights'), findsOneWidget);
    expect(_navTab('My Profile'), findsOneWidget);
  });

  testWidgets('tapping each tab reveals that tab\'s own content', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'app_language': 'en'});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(_wrap(const BottomNavShell(), prefs));
    await tester.pumpAndSettle();

    // Starts on Home.
    expect(find.text('Hello, Ahmet!'), findsOneWidget);

    await tester.tap(_navTab('Search'));
    await tester.pumpAndSettle();
    expect(find.text('Search features and services'), findsOneWidget);

    await tester.tap(_navTab('Garage'));
    await tester.pumpAndSettle();
    // Not findsOneWidget: Home's own vehicle card shows the same "Fuel
    // Level" stat, and every tab stays mounted (for the wheel nav's page
    // slide) rather than being torn down when it's not the active one.
    expect(find.text('Fuel Level'), findsWidgets);

    await tester.tap(_navTab('Insights'));
    await tester.pumpAndSettle();
    expect(find.text('Premium'), findsOneWidget);

    await tester.tap(_navTab('My Profile'));
    await tester.pumpAndSettle();
    expect(find.text('My Profile'), findsOneWidget);
  });

  testWidgets(
    'selecting a language during onboarding updates copy immediately',
    (tester) async {
      SharedPreferences.setMockInitialValues({'app_language': 'en'});
      final prefs = await SharedPreferences.getInstance();

      // The intro video page's glow button animates continuously, so this
      // flow uses bounded pump()s rather than pumpAndSettle() (which would
      // never see the widget tree go idle). Adjacent PageView pages carry
      // their own "Continue" button, so each tap targets the hit-testable
      // one — the page actually on screen.
      await tester.pumpWidget(_wrap(const OnboardingScreen(), prefs));
      await tester.pump();

      // Page 1: intro video -> Continue to the overview page.
      await tester.tap(find.text('Continue').hitTestable());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      // Page 2: overview -> Continue to language selection.
      await tester.tap(find.text('Continue').hitTestable());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.text('Choose your language'), findsOneWidget);

      await tester.tap(find.text('Türkçe'));
      await tester.pump();

      // The same page's own copy switches language without restarting.
      expect(find.text('Dilinizi seçin'), findsOneWidget);
    },
  );
}
