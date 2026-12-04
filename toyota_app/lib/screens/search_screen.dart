import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import 'book_service_screen.dart';
import 'compare_screen.dart';
import 'expenses_screen.dart';
import 'health_check_screen.dart';
import 'insights_screen.dart';
import 'key_sharing_screen.dart';
import 'location_screen.dart';
import 'loyalty_screen.dart';
import 'maintenance_screen.dart';
import 'nearby_service_screen.dart';
import 'notifications_screen.dart';
import 'order_history_screen.dart';
import 'premium_screen.dart';
import 'remote_connect_screen.dart';
import 'showroom_screen.dart';
import 'sos_screen.dart';
import 'store_screen.dart';
import 'test_drive_screen.dart';
import 'trade_in_screen.dart';
import 'package:hugeicons/hugeicons.dart';

class _SearchEntry {
  final List<List<dynamic>> icon;
  final String titleKey;
  final WidgetBuilder builder;

  const _SearchEntry(this.icon, this.titleKey, this.builder);
}

final _entries = <_SearchEntry>[
  _SearchEntry(
    HugeIcons.strokeRoundedWrench01,
    'maintenance_title',
    (_) => const MaintenanceScreen(),
  ),
  _SearchEntry(
    HugeIcons.strokeRoundedChartBarLine,
    'expenses_title',
    (_) => const ExpensesScreen(),
  ),
  _SearchEntry(
    HugeIcons.strokeRoundedAnalytics01,
    'insights_title',
    (_) => const InsightsScreen(),
  ),
  _SearchEntry(
    HugeIcons.strokeRoundedSquareUnlock01,
    'remote_title',
    (_) => const RemoteConnectScreen(),
  ),
  _SearchEntry(
    HugeIcons.strokeRoundedFavourite,
    'health_title',
    (_) => const HealthCheckScreen(),
  ),
  _SearchEntry(
    HugeIcons.strokeRoundedMapsLocation02,
    'location_title',
    (_) => const LocationScreen(),
  ),
  _SearchEntry(
    HugeIcons.strokeRoundedCustomerSupport,
    'nearby_title',
    (_) => const NearbyServiceScreen(),
  ),
  _SearchEntry(
    HugeIcons.strokeRoundedCalendar03,
    'book_service_title',
    (_) => const BookServiceScreen(),
  ),
  _SearchEntry(
    HugeIcons.strokeRoundedNotification01,
    'notifications_title',
    (_) => const NotificationsScreen(),
  ),
  _SearchEntry(
    HugeIcons.strokeRoundedStore01,
    'store_title',
    (_) => const StoreScreen(),
  ),
  _SearchEntry(
    HugeIcons.strokeRoundedCar05,
    'showroom_title',
    (_) => const ShowroomScreen(),
  ),
  _SearchEntry(
    HugeIcons.strokeRoundedSteering,
    'qa_test_drive',
    (_) => const TestDriveScreen(),
  ),
  _SearchEntry(
    HugeIcons.strokeRoundedGitCompare,
    'compare_title',
    (_) => const CompareScreen(),
  ),
  _SearchEntry(
    HugeIcons.strokeRoundedExchange02,
    'tradein_title',
    (_) => const TradeInScreen(),
  ),
  _SearchEntry(
    HugeIcons.strokeRoundedStar,
    'premium_title',
    (_) => const PremiumScreen(),
  ),
  _SearchEntry(
    HugeIcons.strokeRoundedAward01,
    'loyalty_title',
    (_) => const LoyaltyScreen(),
  ),
  _SearchEntry(
    HugeIcons.strokeRoundedInvoice03,
    'order_history_title',
    (_) => const OrderHistoryScreen(),
  ),
  _SearchEntry(
    HugeIcons.strokeRoundedUserSharing,
    'keyshare_title',
    (_) => const KeySharingScreen(),
  ),
  _SearchEntry(
    HugeIcons.strokeRoundedAlert02,
    'sos_title',
    (_) => const SosScreen(),
  ),
];

/// Fifth bottom-nav destination: a single searchable list of every feature
/// and service screen in the app, filtered as the user types.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tablet = context.isTablet;
    final query = _query.trim().toLowerCase();
    final results = query.isEmpty
        ? _entries
        : _entries
              .where(
                (e) => context.tr(e.titleKey).toLowerCase().contains(query),
              )
              .toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                tablet ? 40 : 20,
                tablet ? 16 : 12,
                tablet ? 40 : 20,
                12,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(AppRadius.chip),
                  border: Border.all(color: AppColors.divider),
                ),
                child: TextField(
                  controller: _controller,
                  onChanged: (v) => setState(() => _query = v),
                  style: const TextStyle(color: AppColors.textPrimary),
                  cursorColor: AppColors.primaryBlue,
                  decoration: InputDecoration(
                    hintText: context.tr('search_hint'),
                    hintStyle: const TextStyle(color: AppColors.textSecondary),
                    prefixIcon: const Padding(
                      padding: EdgeInsets.all(12),
                      child: HugeIcon(
                        icon: HugeIcons.strokeRoundedSearch01,
                        color: AppColors.textSecondary,
                        size: 20,
                      ),
                    ),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () => setState(() {
                              _controller.clear();
                              _query = '';
                            }),
                            icon: const HugeIcon(
                              icon: HugeIcons.strokeRoundedDelete02,
                              color: AppColors.textSecondary,
                              size: 18,
                            ),
                          ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),
            Expanded(
              child: results.isEmpty
                  ? Center(
                      child: Text(
                        context.tr('search_no_results'),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    )
                  : ListView.separated(
                      // Bottom padding clears the floating wheel nav, which
                      // the list now scrolls behind.
                      padding: EdgeInsets.fromLTRB(
                        tablet ? 40 : 20,
                        0,
                        tablet ? 40 : 20,
                        100,
                      ),
                      itemCount: results.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, i) {
                        final entry = results[i];
                        return InkWell(
                          borderRadius: BorderRadius.circular(AppRadius.card),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: entry.builder),
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.card,
                              borderRadius: BorderRadius.circular(
                                AppRadius.card,
                              ),
                              border: Border.all(color: AppColors.divider),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryBlue.withValues(
                                      alpha: 0.1,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: HugeIcon(
                                    icon: entry.icon,
                                    color: AppColors.primaryBlue,
                                    size: 18,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    context.tr(entry.titleKey),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                HugeIcon(
                                  icon: HugeIcons.strokeRoundedArrowRight01,
                                  color: AppColors.textSecondary,
                                  size: 18,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
