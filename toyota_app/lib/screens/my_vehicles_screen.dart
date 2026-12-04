import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/strings.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/app_back_button.dart';
import 'add_vehicle_screen.dart';
import 'package:hugeicons/hugeicons.dart';

/// The customer's own garage — separate from the demo Vehicle fleet that
/// backs the Garage tab and every other vehicle-dependent screen (SOS,
/// service booking, remote connect, ...). Starts empty; only what's added
/// here shows up here.
class MyVehiclesScreen extends StatelessWidget {
  const MyVehiclesScreen({super.key});

  void _openAddVehicle(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddVehicleScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vehicles = context.watch<AppState>().userVehicles;
    final tablet = context.isTablet;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        centerTitle: true,
        title: Text(context.tr('my_vehicles')),
      ),
      body: SafeArea(
        child: vehicles.isEmpty
            ? _emptyState(context, tablet)
            : ListView.separated(
                padding: EdgeInsets.fromLTRB(
                  tablet ? 40 : 20,
                  16,
                  tablet ? 40 : 20,
                  32,
                ),
                itemCount: vehicles.length,
                separatorBuilder: (_, _) => const SizedBox(height: 14),
                itemBuilder: (context, i) => _vehicleCard(context, vehicles[i]),
              ),
      ),
      // Only once there's already at least one vehicle — the empty state
      // has its own full-width CTA, so showing both would be redundant.
      floatingActionButton: vehicles.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _openAddVehicle(context),
              backgroundColor: AppColors.primaryBlue,
              icon: const HugeIcon(
                icon: HugeIcons.strokeRoundedAddCircle,
                color: Colors.white,
                size: 20,
              ),
              label: Text(
                context.tr('add_vehicle'),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
    );
  }

  Widget _vehicleCard(BuildContext context, UserVehicle vehicle) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.divider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 1.9,
                child: vehicle.imageBytes == null
                    ? Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.primaryBlue.withValues(alpha: 0.18),
                              AppColors.primaryBlue.withValues(alpha: 0.05),
                            ],
                          ),
                        ),
                        child: Center(
                          child: HugeIcon(
                            icon: HugeIcons.strokeRoundedCar05,
                            color: AppColors.primaryBlue,
                            size: 36,
                          ),
                        ),
                      )
                    : Image.memory(
                        vehicle.imageBytes!,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
              ),
              // Scrim so the delete button reads clearly over a bright
              // photo, without needing an opaque backing of its own.
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 56,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.32),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: _CardIconButton(
                  icon: HugeIcons.strokeRoundedDelete02,
                  onTap: () => context.read<AppState>().removeUserVehicle(vehicle.id),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vehicle.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                _PlateBadge(plate: vehicle.plate),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(BuildContext context, bool tablet) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/images/empty_car.png', width: tablet ? 260 : 200),
            const SizedBox(height: 22),
            Text(
              context.tr('my_vehicles_empty_title'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              context.tr('my_vehicles_empty_subtitle'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () => _openAddVehicle(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.button),
                  ),
                  elevation: 0,
                ),
                icon: const HugeIcon(
                  icon: HugeIcons.strokeRoundedAddCircle,
                  color: Colors.white,
                  size: 20,
                ),
                label: Text(
                  context.tr('add_vehicle'),
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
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

/// Small circular button that floats over the vehicle photo — same spot a
/// favorite/heart button sits in a card-based listing, used here for
/// removing the vehicle instead.
class _CardIconButton extends StatelessWidget {
  final dynamic icon;
  final VoidCallback onTap;

  const _CardIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: AppColors.background.withValues(alpha: 0.55),
          shape: BoxShape.circle,
        ),
        child: HugeIcon(icon: icon, color: Colors.white, size: 15),
      ),
    );
  }
}

/// Renders the plate like an actual license plate — white, black lettering,
/// letter-spaced — rather than plain secondary text, so it reads instantly
/// as a plate number instead of another line of copy.
class _PlateBadge extends StatelessWidget {
  final String plate;

  const _PlateBadge({required this.plate});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: Colors.black.withValues(alpha: 0.15)),
      ),
      child: Text(
        plate,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.black,
          fontSize: 12.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}
