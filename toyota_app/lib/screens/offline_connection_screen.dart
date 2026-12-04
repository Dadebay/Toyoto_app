import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../widgets/looping_video_background.dart';

/// Sampled directly from the source clip's own backdrop, so the letterbox
/// area above and below the contained video continues the video's gradient
/// instead of butting against a flat color at a visible seam.
const _videoBackdropTop = Color(0xFF0A0C10);
const _videoBackdropMid = Color(0xFF0C1114);
const _videoBackdropBottom = Color(0xFF0B1013);

/// Shown when the connected-car demo can't reach the (simulated) vehicle, or
/// when onboarding/app launch detects no network. The video is contained so
/// its cloud/car artwork is never cropped, and the "no connection" messaging
/// and retry action sit below it.
class OfflineConnectionScreen extends StatelessWidget {
  final VoidCallback onRetry;

  const OfflineConnectionScreen({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppSystemOverlay.forDarkScreens,
      child: Scaffold(
        backgroundColor: _videoBackdropTop,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    _videoBackdropTop,
                    _videoBackdropMid,
                    _videoBackdropBottom,
                  ],
                  stops: [0, 0.5, 1],
                ),
              ),
            ),
            const LoopingVideoBackground(
              assetPath: 'assets/videos/offline_connection.mp4',
              fit: BoxFit.contain,
              // Transparent so the matched gradient above fills the
              // letterbox area rather than a flat color of its own.
              backgroundColor: Colors.transparent,
              fallback: SizedBox.shrink(),
            ),
            // Settles the lower part of the frame into the same backdrop
            // tone the text sits on, so the copy stays legible on tall
            // screens where the video reaches further down.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.transparent,
                    _videoBackdropBottom,
                  ],
                  stops: [0, 0.6, 0.92],
                ),
              ),
            ),
            SafeArea(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 0, 28, 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        context.tr('offline_title'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        context.tr('offline_body'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 13.5,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: onRetry,
                          child: Text(context.tr('offline_try_again')),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
