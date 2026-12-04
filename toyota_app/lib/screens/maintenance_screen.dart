import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/mock_data.dart';
import '../l10n/strings.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/app_card.dart';
import '../widgets/health_score_ring.dart';
import '../widgets/quick_action_grid.dart';
import '../widgets/section_header.dart';
import 'book_service_screen.dart';
import 'health_check_screen.dart';
import 'service_history_screen.dart';
import 'service_tracking_screen.dart';
import 'package:hugeicons/hugeicons.dart';

/// Maintenance hub: at-a-glance vehicle health plus quick entry points into
/// booking, tracking, and history — the service-focused counterpart to the
/// broader ownership overview on the Garage tab.
class MaintenanceScreen extends StatelessWidget {
  const MaintenanceScreen({super.key});

  List<QuickAction> _quickActions(BuildContext context) {
    return [
      QuickAction(
        icon: HugeIcons.strokeRoundedCalendar03,
        label: context.tr('qa_service_booking'),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const BookServiceScreen()),
        ),
      ),
      QuickAction(
        icon: HugeIcons.strokeRoundedFavourite,
        label: context.tr('qa_health'),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const HealthCheckScreen()),
        ),
      ),
      QuickAction(
        icon: HugeIcons.strokeRoundedFile02,
        label: context.tr('qa_service_history'),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ServiceHistoryScreen(vehicle: MockData.myVehicle),
          ),
        ),
      ),
    ];
  }

  Widget _overviewCard(BuildContext context, bool tablet) {
    final vehicle = MockData.myVehicle;
    return AppCard(
      child: Row(
        children: [
          HealthScoreRing(
            score: MockData.overallHealthScore,
            size: tablet ? 88 : 72,
          ),
          SizedBox(width: tablet ? 20 : 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('maintenance_overview'),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: tablet ? 17 : 15,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  vehicle.model,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: tablet ? 14 : null,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${context.tr('upcoming_service')}: ${vehicle.nextServiceKm} km · ${vehicle.nextServiceDate.day}.${vehicle.nextServiceDate.month}.${vehicle.nextServiceDate.year}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: tablet ? 13.5 : 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _activeServiceCard(
    BuildContext context,
    ServiceTicket ticket,
    bool tablet,
  ) {
    return AppCard(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ServiceTrackingScreen()),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: HugeIcon(
              icon: HugeIcons.strokeRoundedWrench01,
              color: AppColors.warning,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('svc_home_card_title'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  '${context.tr('svc_step_label')} ${ticket.currentStep}/5',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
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

  @override
  Widget build(BuildContext context) {
    final tablet = context.isTablet;
    final activeTicket = context.watch<AppState>().activeServiceTicket;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            tablet ? 40 : 20,
            tablet ? 16 : 12,
            tablet ? 40 : 20,
            100,
          ),
          children: [
            Text(
              context.tr('maintenance_title'),
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            SizedBox(height: tablet ? 20 : 16),
            _overviewCard(context, tablet),
            if (activeTicket != null) ...[
              SizedBox(height: tablet ? 16 : 14),
              _activeServiceCard(context, activeTicket, tablet),
            ],
            SizedBox(height: tablet ? 26 : 22),
            SectionHeader(title: context.tr('maintenance_title')),
            SizedBox(height: tablet ? 16 : 14),
            QuickActionGrid(actions: _quickActions(context)),
          ],
        ),
      ),
    );
  }
}
