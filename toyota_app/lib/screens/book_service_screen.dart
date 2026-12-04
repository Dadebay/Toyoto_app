import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/mock_data.dart';
import '../l10n/strings.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/app_back_button.dart';
import '../widgets/app_card.dart';
import '../widgets/section_header.dart';
import 'service_tracking_screen.dart';
import 'package:hugeicons/hugeicons.dart';

const _weekdayShort = {
  AppLanguage.tk: ['Duş', 'Siş', 'Çar', 'Pen', 'Anna', 'Şen', 'Ýek'],
  AppLanguage.en: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
  AppLanguage.ru: ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'],
};

class BookServiceScreen extends StatefulWidget {
  const BookServiceScreen({super.key});

  @override
  State<BookServiceScreen> createState() => _BookServiceScreenState();
}

class _BookServiceScreenState extends State<BookServiceScreen> {
  int _serviceIndex = 0;
  int _dealerIndex = 0;
  late final List<DateTime> _quickDates;
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    _quickDates = List.generate(
      10,
      (i) => DateTime.now().add(Duration(days: i + 1)),
    );
    _date = _quickDates[2];
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static const _serviceKeys = [
    'oil_change',
    'periodic_maintenance',
    'tire_service',
    'brake_check',
  ];
  static const _serviceIcons = [
    HugeIcons.strokeRoundedOilBarrel,
    HugeIcons.strokeRoundedWrench01,
    HugeIcons.strokeRoundedTire,
    HugeIcons.strokeRoundedTire,
  ];

  Widget _serviceChips(bool tablet) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: tablet ? 14 : 10,
      crossAxisSpacing: tablet ? 14 : 10,
      childAspectRatio: tablet ? 1.7 : 1.5,
      children: List.generate(_serviceKeys.length, (i) {
        final selected = _serviceIndex == i;
        return GestureDetector(
          onTap: () => setState(() => _serviceIndex = i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: EdgeInsets.all(tablet ? 16 : 12),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.primaryBlue.withValues(alpha: 0.06)
                  : AppColors.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: selected ? AppColors.primaryBlue : AppColors.divider,
                width: selected ? 1.5 : 1,
              ),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: AppColors.primaryBlue.withValues(alpha: 0.15),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: tablet ? 40 : 34,
                      height: tablet ? 40 : 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primaryBlue
                            : AppColors.primaryBlue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: HugeIcon(
                        icon: _serviceIcons[i],
                        size: tablet ? 21 : 18,
                        color: selected ? Colors.white : AppColors.primaryBlue,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      context.tr(_serviceKeys[i]),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: tablet ? 14.5 : 12.5,
                        height: 1.15,
                      ),
                    ),
                  ],
                ),
                if (selected)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: HugeIcon(
                      icon: HugeIcons.strokeRoundedCheckmarkCircle02,
                      color: AppColors.primaryBlue,
                      size: tablet ? 20 : 17,
                    ),
                  ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _dealerCard(Dealer selectedDealer, List<Dealer> dealers, bool tablet) {
    return AppCard(
      onTap: () => _pickDealer(context, dealers),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(tablet ? 14 : 10),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: HugeIcon(
              icon: HugeIcons.strokeRoundedStore02,
              color: AppColors.primaryBlue,
              size: tablet ? 26 : 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  selectedDealer.name,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: tablet ? 16 : null,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  selectedDealer.address,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: tablet ? 14 : null,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const HugeIcon(
            icon: HugeIcons.strokeRoundedArrowRight01,
            color: AppColors.textSecondary,
          ),
        ],
      ),
    );
  }

  Widget _dateRow(AppLanguage lang, bool tablet) {
    return SizedBox(
      height: tablet ? 90 : 74,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _quickDates.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          if (i == _quickDates.length) {
            return _MoreDateButton(
              selected: !_quickDates.any((d) => _isSameDay(d, _date)),
              tablet: tablet,
              onTap: () async {
                final picked = await _showThemedDatePicker(context);
                if (picked != null) setState(() => _date = picked);
              },
            );
          }
          final d = _quickDates[i];
          final selected = _isSameDay(d, _date);
          final weekday = _weekdayShort[lang]![d.weekday - 1];
          return _DateChip(
            weekday: weekday,
            day: d.day,
            selected: selected,
            tablet: tablet,
            onTap: () => setState(() => _date = d),
          );
        },
      ),
    );
  }

  Widget _confirmButton(bool tablet) {
    return ElevatedButton(
      onPressed: () => _confirm(context),
      style: tablet
          ? ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 18),
              textStyle: const TextStyle(fontSize: 16),
            )
          : null,
      child: Text(context.tr('confirm_booking')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dealers = MockData.dealers;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        centerTitle: true,
        title: Text(context.tr('book_service_title')),
      ),
      body: context.isTablet
          ? _buildTabletLayout(context, dealers)
          : _buildPhoneLayout(context, dealers),
    );
  }

  Widget _buildPhoneLayout(BuildContext context, List<Dealer> dealers) {
    final lang = context.watch<AppState>().language;
    final selectedDealer = dealers[_dealerIndex];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        SectionHeader(title: context.tr('select_service_type')),
        const SizedBox(height: 12),
        _serviceChips(false),
        const SizedBox(height: 26),
        SectionHeader(title: context.tr('select_dealer')),
        const SizedBox(height: 12),
        _dealerCard(selectedDealer, dealers, false),
        const SizedBox(height: 26),
        SectionHeader(title: context.tr('select_date')),
        const SizedBox(height: 12),
        _dateRow(lang, false),
        const SizedBox(height: 34),
        _confirmButton(false),
      ],
    );
  }

  /// iPad splits the form into a selection column (service type + dealer)
  /// and a scheduling column (date + confirm), instead of stacking every
  /// step in one centered phone-width column.
  Widget _buildTabletLayout(BuildContext context, List<Dealer> dealers) {
    final lang = context.watch<AppState>().language;
    final selectedDealer = dealers[_dealerIndex];

    return ListView(
      padding: const EdgeInsets.fromLTRB(32, 16, 32, 32),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(title: context.tr('select_service_type')),
                  const SizedBox(height: 14),
                  _serviceChips(true),
                  const SizedBox(height: 30),
                  SectionHeader(title: context.tr('select_dealer')),
                  const SizedBox(height: 14),
                  _dealerCard(selectedDealer, dealers, true),
                ],
              ),
            ),
            const SizedBox(width: 32),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(title: context.tr('select_date')),
                  const SizedBox(height: 14),
                  _dateRow(lang, true),
                  const SizedBox(height: 40),
                  _confirmButton(true),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<DateTime?> _showThemedDatePicker(BuildContext context) {
    return showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(
              context,
            ).colorScheme.copyWith(primary: AppColors.primaryBlue),
          ),
          child: child!,
        );
      },
    );
  }

  void _pickDealer(BuildContext context, List<Dealer> dealers) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          decoration: const BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  context.tr('select_dealer'),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              ...List.generate(dealers.length, (i) {
                final d = dealers[i];
                final selected = i == _dealerIndex;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      setState(() => _dealerIndex = i);
                      Navigator.pop(sheetContext);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primaryBlue.withValues(alpha: 0.06)
                            : AppColors.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: selected
                              ? AppColors.primaryBlue
                              : AppColors.divider,
                          width: selected ? 1.5 : 1,
                        ),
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
                            child: const HugeIcon(
                              icon: HugeIcons.strokeRoundedStore02,
                              color: AppColors.primaryBlue,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  d.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13.5,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  d.address,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${d.distanceKm.toStringAsFixed(1)} km',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                          if (selected) ...[
                            const SizedBox(width: 8),
                            const HugeIcon(
                              icon: HugeIcons.strokeRoundedCheckmarkCircle02,
                              color: AppColors.primaryBlue,
                              size: 20,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _confirm(BuildContext context) {
    final appState = context.read<AppState>();
    appState.startServiceTicket(
      ServiceTicket(
        vehicle: MockData.myVehicle,
        currentStep: 0,
        startedAt: DateTime.now(),
        estimatedReadyAt: DateTime.now().add(const Duration(hours: 3)),
      ),
    );
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 36),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const HugeIcon(
                  icon: HugeIcons.strokeRoundedCheckmarkCircle02,
                  color: AppColors.success,
                  size: 28,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                context.tr('booking_confirmed'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${MockData.dealers[_dealerIndex].name}\n${_date.day.toString().padLeft(2, '0')}.${_date.month.toString().padLeft(2, '0')}.${_date.year}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ServiceTrackingScreen(),
                      ),
                    );
                  },
                  child: Text(context.tr('svc_track_title')),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('OK'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DateChip extends StatelessWidget {
  final String weekday;
  final int day;
  final bool selected;
  final bool tablet;
  final VoidCallback onTap;

  const _DateChip({
    required this.weekday,
    required this.day,
    required this.selected,
    required this.onTap,
    this.tablet = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: tablet ? 68 : 56,
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryBlue : AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.primaryBlue : AppColors.divider,
          ),
        ),
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              weekday,
              style: TextStyle(
                fontSize: tablet ? 13 : 11,
                fontWeight: FontWeight.w600,
                color: selected
                    ? Colors.white.withValues(alpha: 0.85)
                    : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$day',
              style: TextStyle(
                fontSize: tablet ? 20 : 17,
                fontWeight: FontWeight.w800,
                color: selected ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MoreDateButton extends StatelessWidget {
  final bool selected;
  final bool tablet;
  final VoidCallback onTap;

  const _MoreDateButton({
    required this.selected,
    required this.onTap,
    this.tablet = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: tablet ? 68 : 56,
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryBlue : AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.primaryBlue : AppColors.divider,
          ),
        ),
        alignment: Alignment.center,
        child: HugeIcon(
          icon: HugeIcons.strokeRoundedCalendar03,
          color: selected ? Colors.white : AppColors.primaryBlue,
          size: tablet ? 26 : 22,
        ),
      ),
    );
  }
}
