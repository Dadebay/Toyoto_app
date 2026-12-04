import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/app_back_button.dart';
import '../widgets/app_card.dart';
import '../widgets/health_score_ring.dart';
import '../widgets/monthly_expense_bar_chart.dart';
import '../widgets/section_header.dart';
import 'premium_screen.dart';
import 'package:hugeicons/hugeicons.dart';

Color _statusColor(int score) {
  if (score >= 90) return AppColors.success;
  if (score >= 75) return AppColors.warning;
  return AppColors.error;
}

/// Combines the expense trend and vehicle-health breakdown that were
/// previously only viewable separately, as a single at-a-glance analytics
/// screen.
class InsightsScreen extends StatelessWidget {
  final bool showBackButton;

  const InsightsScreen({super.key, this.showBackButton = true});

  Widget _premiumCard(BuildContext context, bool tablet) {
    return AppCard(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PremiumScreen()),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: HugeIcon(
              icon: HugeIcons.strokeRoundedStar,
              color: AppColors.primaryBlue,
              size: tablet ? 22 : 18,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              context.tr('premium_title'),
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: tablet ? 16 : 14,
              ),
            ),
          ),
          HugeIcon(
            icon: HugeIcons.strokeRoundedArrowRight01,
            color: AppColors.textSecondary,
          ),
        ],
      ),
    );
  }

  Widget _spendCard(BuildContext context, bool tablet) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('insights_spend_trend'),
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: tablet ? 16 : 14,
            ),
          ),
          SizedBox(height: tablet ? 18 : 14),
          MonthlyExpenseBarChart(
            data: MockData.monthlyExpenses,
            height: tablet ? 200 : 160,
          ),
        ],
      ),
    );
  }

  Widget _healthCard(BuildContext context, bool tablet) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.tr('insights_health_breakdown'),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: tablet ? 16 : 14,
                  ),
                ),
              ),
              HealthScoreRing(
                score: MockData.overallHealthScore,
                size: tablet ? 48 : 40,
              ),
            ],
          ),
          SizedBox(height: tablet ? 18 : 14),
          ...MockData.healthMetrics.map((m) {
            final color = _statusColor(m.score);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  HugeIcon(icon: m.icon, color: color, size: tablet ? 20 : 17),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      context.tr(m.key),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: tablet ? 14.5 : 12.5,
                      ),
                    ),
                  ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: SizedBox(
                      width: tablet ? 100 : 72,
                      height: 6,
                      child: LinearProgressIndicator(
                        value: m.score / 100,
                        backgroundColor: AppColors.divider,
                        valueColor: AlwaysStoppedAnimation(color),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 32,
                    child: Text(
                      '${m.score}%',
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: tablet ? 13 : 11,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tablet = context.isTablet;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: showBackButton ? const AppBackButton() : null,
        centerTitle: true,
        title: Text(context.tr('insights_title')),
      ),
      body: SafeArea(
        child: ListView(
          // Bottom padding clears the floating wheel nav, which the list
          // now scrolls behind.
          padding: EdgeInsets.fromLTRB(
            tablet ? 40 : 20,
            tablet ? 16 : 12,
            tablet ? 40 : 20,
            100,
          ),
          children: [
            _premiumCard(context, tablet),
            SizedBox(height: tablet ? 24 : 20),
            SectionHeader(title: context.tr('insights_spend_trend')),
            SizedBox(height: tablet ? 16 : 12),
            _spendCard(context, tablet),
            SizedBox(height: tablet ? 24 : 20),
            SectionHeader(title: context.tr('insights_health_breakdown')),
            SizedBox(height: tablet ? 16 : 12),
            _healthCard(context, tablet),
          ],
        ),
      ),
    );
  }
}
