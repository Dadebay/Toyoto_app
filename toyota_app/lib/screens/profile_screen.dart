import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/mock_data.dart';
import '../l10n/strings.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/app_card.dart';
import '../widgets/looping_video_background.dart';
import '../widgets/section_header.dart';
import 'edit_profile_screen.dart';
import 'login_screen.dart';
import 'loyalty_screen.dart';
import 'my_vehicles_screen.dart';
import 'notifications_screen.dart';
import 'order_history_screen.dart';
import 'premium_screen.dart';
import 'settings_screen.dart';
import 'package:hugeicons/hugeicons.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      // authStateChanges() doesn't fire when an anonymous session gets
      // upgraded via linkWithCredential — the uid stays the same, only
      // isAnonymous flips. userChanges() covers that case too, which is
      // what keeps this "Sign in" tile flipping to "Log Out" right after
      // sign-up without the user having to leave and re-enter the tab.
      stream: FirebaseAuth.instance.userChanges(),
      builder: (context, snapshot) {
        return SafeArea(
          child: context.isTablet
              ? _buildTabletLayout(context)
              : _buildPhoneLayout(context),
        );
      },
    );
  }

  Widget _buildPhoneLayout(BuildContext context) {
    final userVehicleCount = context.watch<AppState>().userVehicles.length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
      children: [
        Text(
          context.tr('profile_title'),
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 18),
        const _ProfileHeaderCard(),
        const SizedBox(height: 16),
        const _PremiumPromoCard(),
        const SizedBox(height: 24),
        SectionHeader(title: context.tr('my_vehicles')),
        const SizedBox(height: 12),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _MenuTile(
                icon: HugeIcons.strokeRoundedCar05,
                iconColor: AppColors.primaryBlue,
                label: context.tr('my_vehicles'),
                trailingLabel: '$userVehicleCount',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MyVehiclesScreen()),
                ),
              ),
              const Divider(height: 1, indent: 68),
              _MenuTile(
                icon: HugeIcons.strokeRoundedInvoice03,
                iconColor: const Color(0xFF2B7DE9),
                label: context.tr('order_history_title'),
                trailingLabel: '${MockData.orders.length}',
                previewImages: MockData.orders
                    .map((o) => o.imageAsset)
                    .toList(),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const OrderHistoryScreen()),
                ),
              ),
              const Divider(height: 1, indent: 68),
              _MenuTile(
                icon: HugeIcons.strokeRoundedAward01,
                iconColor: AppColors.warning,
                label: context.tr('loyalty_title'),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoyaltyScreen()),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SectionHeader(title: context.tr('settings_title')),
        const SizedBox(height: 12),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              if (FirebaseAuth.instance.currentUser?.isAnonymous ?? false) ...[
                _MenuTile(
                  icon: HugeIcons.strokeRoundedLogin03,
                  iconColor: AppColors.primaryBlue,
                  label: context.tr('auth_linked_account_menu'),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  ),
                ),
                const Divider(height: 1, indent: 68),
              ],
              _MenuTile(
                icon: HugeIcons.strokeRoundedNotification01,
                iconColor: AppColors.warning,
                label: context.tr('notifications_title'),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const NotificationsScreen(),
                  ),
                ),
              ),
              const Divider(height: 1, indent: 68),
              _MenuTile(
                icon: HugeIcons.strokeRoundedSettings02,
                iconColor: AppColors.textSecondary,
                label: context.tr('settings_title'),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        AppCard(
          padding: EdgeInsets.zero,
          child: _buildAuthTile(context),
        ),
      ],
    );
  }

  /// iPad gets a real two-column layout — a fixed-width profile card on the
  /// left, and the menu sections laid out as 2-up card grids on the right —
  /// instead of a phone-width column floating in a sea of blank margin.
  Widget _buildTabletLayout(BuildContext context) {
    final userVehicleCount = context.watch<AppState>().userVehicles.length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(32, 20, 32, 100),
      children: [
        Text(
          context.tr('profile_title'),
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(fontSize: 32),
        ),
        const SizedBox(height: 24),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 340,
              child: Column(
                children: [
                  const _ProfileHeaderCard(tablet: true),
                  const SizedBox(height: 20),
                  const _PremiumPromoCard(tablet: true),
                  const SizedBox(height: 20),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: _buildAuthTile(context, tablet: true),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 24),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(title: context.tr('my_vehicles')),
                  const SizedBox(height: 12),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        _MenuTile(
                          icon: HugeIcons.strokeRoundedCar05,
                          iconColor: AppColors.primaryBlue,
                          label: context.tr('my_vehicles'),
                          trailingLabel: '$userVehicleCount',
                          tablet: true,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const MyVehiclesScreen(),
                            ),
                          ),
                        ),
                        const Divider(height: 1, indent: 76),
                        _MenuTile(
                          icon: HugeIcons.strokeRoundedInvoice03,
                          iconColor: const Color(0xFF2B7DE9),
                          label: context.tr('order_history_title'),
                          trailingLabel: '${MockData.orders.length}',
                          previewImages: MockData.orders
                              .map((o) => o.imageAsset)
                              .toList(),
                          tablet: true,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const OrderHistoryScreen(),
                            ),
                          ),
                        ),
                        const Divider(height: 1, indent: 76),
                        _MenuTile(
                          icon: HugeIcons.strokeRoundedAward01,
                          iconColor: AppColors.warning,
                          label: context.tr('loyalty_title'),
                          tablet: true,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LoyaltyScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  SectionHeader(title: context.tr('settings_title')),
                  const SizedBox(height: 12),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        if (FirebaseAuth.instance.currentUser?.isAnonymous ?? false) ...[
                          _MenuTile(
                            icon: HugeIcons.strokeRoundedLogin03,
                            iconColor: AppColors.primaryBlue,
                            label: context.tr('auth_linked_account_menu'),
                            tablet: true,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const LoginScreen()),
                            ),
                          ),
                          const Divider(height: 1, indent: 76),
                        ],
                        _MenuTile(
                          icon: HugeIcons.strokeRoundedNotification01,
                          iconColor: AppColors.warning,
                          label: context.tr('notifications_title'),
                          tablet: true,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const NotificationsScreen(),
                            ),
                          ),
                        ),
                        const Divider(height: 1, indent: 76),
                        _MenuTile(
                          icon: HugeIcons.strokeRoundedSettings02,
                          iconColor: AppColors.textSecondary,
                          label: context.tr('settings_title'),
                          tablet: true,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SettingsScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Anonymous users (never signed in with a real account) get a "Login"
  /// tile that opens [AuthScreen]; signed-in users get "Log Out" with the
  /// confirmation dialog.
  Widget _buildAuthTile(BuildContext context, {bool tablet = false}) {
    final isAnonymous = FirebaseAuth.instance.currentUser?.isAnonymous ?? true;
    if (isAnonymous) {
      return _MenuTile(
        icon: HugeIcons.strokeRoundedLogin03,
        iconColor: AppColors.primaryBlue,
        label: context.tr('auth_linked_account_menu'),
        labelColor: AppColors.primaryBlue,
        showChevron: false,
        tablet: tablet,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        ),
      );
    }
    return _MenuTile(
      icon: HugeIcons.strokeRoundedLogout03,
      iconColor: AppColors.primaryBlue,
      label: context.tr('logout'),
      labelColor: AppColors.primaryBlue,
      showChevron: false,
      tablet: tablet,
      onTap: () => _confirmLogout(context),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 36),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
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
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const HugeIcon(
                    icon: HugeIcons.strokeRoundedLogout03,
                    color: AppColors.primaryBlue,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  context.tr('logout'),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  context.tr('logout_confirm_message'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                    ),
                    child: Text(context.tr('cancel')),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      FirebaseAuth.instance.signOut();
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.error,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(context.tr('logout')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileHeaderCard extends StatelessWidget {
  final bool tablet;

  const _ProfileHeaderCard({this.tablet = false});

  void _openEditProfile(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EditProfileScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final avatarSize = tablet ? 92.0 : 72.0;
    final appState = context.watch<AppState>();
    final userVehicleCount = appState.userVehicles.length;
    final profile = appState.profile;
    final photoBytes = profile.photoBytes;
    final user = FirebaseAuth.instance.currentUser;
    final isAnonymous = user?.isAnonymous ?? true;
    final accountName = user?.displayName;
    final accountEmail = user?.email;
    // Falls back to the signed-in Google/email identity when the user
    // hasn't filled out their own name/phone in Edit Profile yet — an empty
    // card right after signing in read as broken, since nothing on it
    // reflected the account they'd just connected.
    final displayName = profile.name.isNotEmpty
        ? profile.name
        : (!isAnonymous && (accountName?.isNotEmpty ?? false))
        ? accountName!
        : (!isAnonymous && (accountEmail?.isNotEmpty ?? false))
        ? accountEmail!
        : context.tr('profile_name_placeholder');
    final displaySubtitle = profile.phone.isNotEmpty
        ? profile.phone
        : (!isAnonymous &&
                  (accountEmail?.isNotEmpty ?? false) &&
                  displayName != accountEmail)
        ? accountEmail!
        : context.tr('profile_phone_placeholder');
    final avatarInitial = profile.name.trim().isNotEmpty
        ? profile.name.trim()[0].toUpperCase()
        : '';
    final memberSinceYear =
        user?.metadata.creationTime?.year ?? DateTime.now().year;
    return Container(
      padding: EdgeInsets.all(tablet ? 26 : 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.black, AppColors.charcoal],
        ),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => _openEditProfile(context),
                child: Stack(
                  children: [
                    Container(
                      width: avatarSize,
                      height: avatarSize,
                      clipBehavior: Clip.antiAlias,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryBlue,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: photoBytes != null
                          ? Image.memory(
                              photoBytes,
                              width: avatarSize,
                              height: avatarSize,
                              fit: BoxFit.cover,
                            )
                          : avatarInitial.isEmpty
                          ? HugeIcon(
                              icon: HugeIcons.strokeRoundedUser,
                              color: Colors.white,
                              size: tablet ? 34 : 26,
                            )
                          : Text(
                              avatarInitial,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: tablet ? 38 : 30,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: EdgeInsets.all(tablet ? 7 : 5),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.black, width: 2),
                        ),
                        child: HugeIcon(
                          icon: HugeIcons.strokeRoundedPencilEdit01,
                          color: AppColors.black,
                          size: tablet ? 16 : 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: tablet ? 21 : 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      displaySubtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: tablet ? 15 : 12.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: isAnonymous
                          ? () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const LoginScreen()),
                            )
                          : null,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: tablet ? 12 : 10,
                          vertical: tablet ? 5 : 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue.withValues(
                            alpha: isAnonymous ? 0.9 : 0.15,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: isAnonymous
                              ? null
                              : Border.all(
                                  color: AppColors.primaryBlue.withValues(alpha: 0.4),
                                ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            HugeIcon(
                              icon: isAnonymous
                                  ? HugeIcons.strokeRoundedLogin03
                                  : HugeIcons.strokeRoundedAward01,
                              color: isAnonymous ? Colors.white : AppColors.primaryBlue,
                              size: tablet ? 14 : 12,
                            ),
                            const SizedBox(width: 5),
                            // Flexible, not a bare Text: the Row above sizes
                            // to its intrinsic content by default, so without
                            // this the badge could overflow the header's
                            // available width instead of eliding.
                            Flexible(
                              child: Text(
                                isAnonymous
                                    ? context.tr('auth_linked_account_menu')
                                    : context.tr('profile_member_label'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  fontSize: tablet ? 13 : 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: tablet ? 26 : 20),
          Row(
            children: [
              Expanded(
                child: _statTile(
                  '$userVehicleCount',
                  context.tr('my_vehicles'),
                ),
              ),
              _divider(),
              Expanded(
                child: _statTile(
                  '${MockData.orders.length}',
                  context.tr('order_history_title'),
                ),
              ),
              _divider(),
              Expanded(
                child: _StatTileStatic(
                  value: '$memberSinceYear',
                  label: context.tr('profile_member_label'),
                  tablet: tablet,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return Container(
      width: 1,
      height: tablet ? 40 : 32,
      color: Colors.white.withValues(alpha: 0.1),
    );
  }

  Widget _statTile(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: tablet ? 21 : 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.55),
            fontSize: tablet ? 13 : 10.5,
          ),
        ),
      ],
    );
  }
}

class _StatTileStatic extends StatelessWidget {
  final String value;
  final String label;
  final bool tablet;

  const _StatTileStatic({
    required this.value,
    required this.label,
    this.tablet = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: tablet ? 21 : 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.55),
            fontSize: tablet ? 13 : 10.5,
          ),
        ),
      ],
    );
  }
}

class _MenuTile extends StatelessWidget {
  final List<List<dynamic>> icon;
  final Color iconColor;
  final String label;
  final Color? labelColor;
  final String? trailingLabel;
  final bool showChevron;
  final List<String>? previewImages;
  final bool tablet;
  final VoidCallback onTap;

  const _MenuTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
    this.labelColor,
    this.trailingLabel,
    this.showChevron = true,
    this.previewImages,
    this.tablet = false,
  });

  Widget _buildLeading() {
    final images = previewImages;
    if (images == null || images.isEmpty) {
      return Container(
        padding: EdgeInsets.all(tablet ? 12 : 9),
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(11),
        ),
        child: HugeIcon(icon: icon, color: iconColor, size: tablet ? 22 : 18),
      );
    }

    // Bigger than the plain icon box above — these are product photos, not
    // glyphs, so they need the extra size to actually read as pictures.
    final previewBoxSize = tablet ? 64.0 : 54.0;
    const stagger = 20.0;
    final shown = images.take(3).toList();
    return SizedBox(
      width: previewBoxSize + (shown.length - 1) * stagger,
      height: previewBoxSize,
      child: Stack(
        children: List.generate(shown.length, (i) {
          return Positioned(
            left: i * stagger,
            child: Container(
              width: previewBoxSize - 4,
              height: previewBoxSize - 4,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surface,
                border: Border.all(color: AppColors.card, width: 2),
              ),
              child: Image.asset(shown[i], fit: BoxFit.contain),
            ),
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: tablet ? 20 : 16,
          vertical: tablet ? 18 : 14,
        ),
        child: Row(
          children: [
            _buildLeading(),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: tablet ? 16 : null,
                  color: labelColor ?? AppColors.textPrimary,
                ),
              ),
            ),
            if (trailingLabel != null) ...[
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: tablet ? 11 : 9,
                  vertical: tablet ? 4 : 3,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  trailingLabel!,
                  style: TextStyle(
                    fontSize: tablet ? 14 : 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            if (showChevron)
              HugeIcon(
                icon: HugeIcons.strokeRoundedArrowRight01,
                color: AppColors.textSecondary,
                size: tablet ? 22 : 18,
              ),
          ],
        ),
      ),
    );
  }
}

/// The Premium screen's video hero, repeated here now that Settings no
/// longer links to Premium directly — this card is the way in from Profile.
class _PremiumPromoCard extends StatelessWidget {
  final bool tablet;

  const _PremiumPromoCard({this.tablet = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: tablet ? 260 : 220,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PremiumScreen()),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: Stack(
            children: [
              const Positioned.fill(
                child: _PlaylistVideoBackground(
                  assetPaths: [
                    'assets/videos/premium_device_connect.mp4',
                    'assets/videos/premium_device_connect_2.mp4',
                  ],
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
              // Lighter than before — the video was getting washed out
              // underneath it.
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.primaryBlue.withValues(alpha: 0.4),
                        AppColors.primaryBlueDark.withValues(alpha: 0.4),
                      ],
                    ),
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  vertical: tablet ? 32 : 26,
                  horizontal: 20,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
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
                        size: tablet ? 28 : 24,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      context.tr('premium_tagline'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: tablet ? 20 : 17,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Cycles through [assetPaths] forever, one clip after another — each plays
/// once (not individually looped) and [_advance] chains straight into the
/// next, wrapping back to the first after the last. A fresh [ValueKey] per
/// clip forces [LoopingVideoBackground] to fully reinitialize with the new
/// asset, since it only loads [LoopingVideoBackground.assetPath] once in
/// initState.
class _PlaylistVideoBackground extends StatefulWidget {
  final List<String> assetPaths;
  final BoxFit fit;
  final Widget? fallback;

  const _PlaylistVideoBackground({
    required this.assetPaths,
    this.fit = BoxFit.cover,
    this.fallback,
  });

  @override
  State<_PlaylistVideoBackground> createState() =>
      _PlaylistVideoBackgroundState();
}

class _PlaylistVideoBackgroundState extends State<_PlaylistVideoBackground> {
  int _index = 0;

  void _advance() {
    if (!mounted) return;
    setState(() => _index = (_index + 1) % widget.assetPaths.length);
  }

  @override
  Widget build(BuildContext context) {
    return LoopingVideoBackground(
      key: ValueKey(_index),
      assetPath: widget.assetPaths[_index],
      fit: widget.fit,
      loop: false,
      onCompleted: _advance,
      fallback: widget.fallback,
    );
  }
}
