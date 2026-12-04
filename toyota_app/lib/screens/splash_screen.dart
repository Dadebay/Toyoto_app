import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../widgets/app_badge.dart';
import '../widgets/bottom_nav_shell.dart';
import '../widgets/looping_video_background.dart';
import 'connectivity_gate.dart';

/// Shown only for returning users (onboarding already completed) on their
/// way back into the app — first-run users skip straight to onboarding
/// instead, see [CarCareApp]. Plays a brief branded video, then hands off
/// through a connectivity check into the main tab shell.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    // Safety net only — the normal path is the video's own onCompleted
    // firing once it finishes playing (~3s). This must stay well past that
    // so a slow-but-working video is never cut off early; it only fires if
    // the video fails to load or play at all.
    Future.delayed(const Duration(milliseconds: 6000), _advance);
  }

  void _advance() {
    if (_navigated || !mounted) return;
    _navigated = true;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => const ConnectivityGate(child: BottomNavShell()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const AppBadge(size: 84),
        const SizedBox(height: 20),
        Text(
          context.tr('app_name'),
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 26,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          context.tr('splash_tagline'),
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );

    final brandedFallback = Center(
      child: Semantics(
        label: context.tr('app_name'),
        child: reduceMotion
            ? content
            : content
                  .animate()
                  .fadeIn(duration: const Duration(milliseconds: 500))
                  .scale(
                    begin: const Offset(0.9, 0.9),
                    end: const Offset(1, 1),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOutBack,
                  ),
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: LoopingVideoBackground(
        assetPath: 'assets/videos/splash.mp4',
        fit: BoxFit.cover,
        loop: false,
        fallback: brandedFallback,
        onCompleted: _advance,
      ),
    );
  }
}
