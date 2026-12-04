import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/app_back_button.dart';
import '../widgets/app_card.dart';
import '../widgets/looping_video_background.dart';
import 'package:hugeicons/hugeicons.dart';

/// Premium / paywall foundation screen. This is a UI shell only: no billing
/// SDK is wired up and no purchase is ever executed here — connecting a real
/// store integration (e.g. RevenueCat) is a follow-up milestone.
class PremiumScreen extends StatelessWidget {
  const PremiumScreen({super.key});

  static const _features = [
    (HugeIcons.strokeRoundedChartBarLine, 'premium_feature_insights'),
    (HugeIcons.strokeRoundedCalendar03, 'premium_feature_priority'),
    (HugeIcons.strokeRoundedCar05, 'premium_feature_multi_vehicle'),
    (HugeIcons.strokeRoundedRobot02, 'premium_feature_ai'),
  ];

  void _showDemoNotice(BuildContext context) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.tr('premium_demo_notice'))));
  }

  @override
  Widget build(BuildContext context) {
    final tablet = context.isTablet;
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        centerTitle: true,
        title: Text(context.tr('premium_title')),
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            tablet ? 40 : 20,
            tablet ? 16 : 12,
            tablet ? 40 : 20,
            32,
          ),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.card),
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: LoopingVideoBackground(
                      assetPath: 'assets/videos/premium_device_connect.mp4',
                      fit: BoxFit.cover,
                      fallback: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.primaryBlue,
                              AppColors.primaryBlueDark,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.primaryBlue.withValues(alpha: 0.72),
                            AppColors.primaryBlueDark.withValues(alpha: 0.72),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      vertical: tablet ? 40 : 32,
                      horizontal: 20,
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            shape: BoxShape.circle,
                          ),
                          child: HugeIcon(
                            icon: HugeIcons.strokeRoundedStar,
                            color: Colors.white,
                            size: tablet ? 32 : 26,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          context.tr('premium_tagline'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: tablet ? 22 : 18,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: tablet ? 24 : 20),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: List.generate(_features.length, (i) {
                  final (icon, key) = _features[i];
                  final isLast = i == _features.length - 1;
                  return Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.all(tablet ? 18 : 15),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.success.withValues(
                                  alpha: 0.12,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: HugeIcon(
                                icon: icon,
                                color: AppColors.success,
                                size: tablet ? 20 : 17,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                context.tr(key),
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: tablet ? 15 : 13.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!isLast)
                        const Divider(height: 1, indent: 16, endIndent: 16),
                    ],
                  );
                }),
              ),
            ),
            SizedBox(height: tablet ? 24 : 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _showDemoNotice(context),
                child: Text(context.tr('premium_cta')),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              context.tr('premium_demo_notice'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: tablet ? 12.5 : 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
