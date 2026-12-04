import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/app_badge.dart';
import 'auth_screen.dart';

/// Shows [child] once signed in, otherwise [AuthScreen]. Sits in front of
/// the main app shell at every entry point (post-onboarding and returning
/// via splash) rather than being a one-time check, so a sign-out from
/// Profile drops straight back to the login screen without a separate
/// navigation path to wire up.
class AuthGate extends StatelessWidget {
  final Widget child;

  const AuthGate({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: Center(child: AppBadge(size: 64)),
          );
        }
        if (snapshot.data != null) return child;
        return const AuthScreen();
      },
    );
  }
}
