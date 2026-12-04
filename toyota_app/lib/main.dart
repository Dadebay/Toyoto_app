import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:car_care/global_safe_area_wrapper.dart';

import 'firebase_options.dart';
import 'screens/connectivity_gate.dart';
import 'screens/onboarding_screen.dart';
import 'screens/splash_screen.dart';
import 'services/firebase_messaging_service.dart';
import 'services/sound_service.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';
import 'utils/route_observer.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(AppSystemOverlay.forDarkScreens);
  SoundService.instance.warmUp();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // There's no login screen in the normal flow — every device still needs a
  // stable Firebase uid so My Vehicles (and anything else user-owned) can be
  // scoped and persisted per-user in Firestore. Anonymous auth gives every
  // installation that uid invisibly; if the user later signs in for real
  // this account can be upgraded via linkWithCredential instead of losing
  // what was saved anonymously.
  if (FirebaseAuth.instance.currentUser == null) {
    try {
      await FirebaseAuth.instance.signInAnonymously();
    } catch (e) {
      debugPrint('Anonymous sign-in failed: $e');
    }
  }
  // Awaited before runApp so the very first frame already reflects the
  // persisted language and onboarding state — this is a fast local read,
  // not the kind of heavy asset load that should stay off the startup path.
  final preferences = await SharedPreferences.getInstance();
  final onboardingComplete = AppState.readOnboardingComplete(preferences);
  // Built here (not inside CarCareApp's Provider) so FirebaseMessagingService
  // can be wired to it below — pushes that arrive land straight in
  // appState.notifications, visible on Profile > Notifications.
  final appState = AppState(preferences: preferences);
  // Fire-and-forget: token/permission prompts and print output shouldn't
  // hold up the first frame.
  unawaited(
    FirebaseMessagingService.instance.init(
      onNotification: appState.addNotification,
    ),
  );
  runApp(
    CarCareApp(appState: appState, onboardingComplete: onboardingComplete),
  );
}

class CarCareApp extends StatelessWidget {
  final AppState appState;

  /// First-run users skip the splash entirely and land straight in
  /// onboarding; the branded splash only plays for returning users on their
  /// way back into the app.
  final bool onboardingComplete;

  const CarCareApp({
    super.key,
    required this.appState,
    required this.onboardingComplete,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: appState,
      child: MaterialApp(
        title: 'CarCare',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        navigatorObservers: [routeObserver],
        home: onboardingComplete
            ? const SplashScreen()
            : const ConnectivityGate(child: OnboardingScreen()),
        builder: (context, child) {
          return GlobalSafeAreaWrapper(child: child ?? const SizedBox.shrink());
        },
      ),
    );
  }
}
