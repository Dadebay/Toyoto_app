import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/strings.dart';
import '../screens/home_screen.dart';
import '../screens/insights_screen.dart';
import '../screens/my_car_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/search_screen.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'package:hugeicons/hugeicons.dart';
import 'wheel_nav_bar.dart';

/// The five primary destinations, wheel order (must stay in lockstep with
/// [_buildScreens] below): Search, Garage, Home (centre — opens by
/// default), Insights, Profile. Everything else (maintenance, connected car
/// demo, premium, expenses, settings/language/account) hangs off these via
/// in-screen links or the search tab, rather than crowding the bar further.
class BottomNavShell extends StatefulWidget {
  final int initialIndex;

  const BottomNavShell({super.key, this.initialIndex = 2});

  @override
  State<BottomNavShell> createState() => _BottomNavShellState();
}

class _BottomNavShellState extends State<BottomNavShell> with SingleTickerProviderStateMixin {
  static const _tabCount = 5;

  late int _selectedIndex = widget.initialIndex.clamp(0, 4);
  late int _prevIndex = _selectedIndex;
  // +1 → the new page slides in from the right (wheel spins forward);
  // -1 → in from the left. Kept in sync with the wheel's rotation direction.
  int _slideDir = 1;

  // Slides the outgoing page out and the incoming one in, matching the
  // wheel nav's turntable spin.
  late final AnimationController _pageCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 380));
  late final Animation<double> _pageAnim = CurvedAnimation(parent: _pageCtrl, curve: Curves.easeInOutCubic);

  @override
  void initState() {
    super.initState();
    _pageCtrl.value = 1; // start settled (no transition on first frame)
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  // Shortest signed step around the ring of tabs — same logic the wheel uses
  // to decide which way to spin, so the page slide and the wheel agree.
  int _circularDir(int from, int to, int n) {
    var x = (to - from) % n;
    if (x < 0) x += n;
    return x <= n / 2 ? 1 : -1;
  }

  void _onTap(int index) {
    if (index == _selectedIndex) return;
    HapticFeedback.lightImpact();
    setState(() {
      _prevIndex = _selectedIndex;
      _slideDir = _circularDir(_selectedIndex, index, _tabCount);
      _selectedIndex = index;
    });
    _pageCtrl.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    // Watch language so switching it rebuilds every tab screen below.
    context.watch<AppState>();

    // Wheel order: Search, Garage, Home (centre), Insights, Profile.
    final screens = [const SearchScreen(), const MyCarScreen(), const HomeScreen(), const InsightsScreen(showBackButton: false), const ProfileScreen()];

    // Labels are spoken by screen readers via Semantics inside WheelNavBar.
    final items = [
      (HugeIcons.strokeRoundedSearch01, context.tr('search_title')),
      (HugeIcons.strokeRoundedCar02, context.tr('garage_title')),
      (HugeIcons.strokeRoundedHome01, context.tr('nav_home')),
      (HugeIcons.strokeRoundedAnalytics01, context.tr('insights_title')),
      (HugeIcons.strokeRoundedUserCircle02, context.tr('profile_title')),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppSystemOverlay.forDarkScreens,
      child: Scaffold(
        // The wheel floats over the content rather than sitting in its own
        // opaque strip, so the body has to run behind it.
        extendBody: true,
        body: _buildAnimatedBody(screens),
        bottomNavigationBar: WheelNavBar(selectedIndex: _selectedIndex, onTap: _onTap, items: items),
      ),
    );
  }

  Widget _buildAnimatedBody(List<Widget> screens) {
    return AnimatedBuilder(
      animation: _pageAnim,
      builder: (context, _) {
        final t = _pageAnim.value;
        // ONE stable structure for every state: all pages live permanently
        // in the same Positioned.fill slots (built once, kept alive like an
        // IndexedStack). Only each page's horizontal translation changes —
        // a paint-only transform — so no page is ever rebuilt or disposed
        // mid-navigation. That keeps heavy pages like HomeScreen (3D car
        // viewer, video background) from re-building on each transition,
        // which is what would otherwise stutter.
        return Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.hardEdge,
          children: List.generate(screens.length, (i) {
            double dx;
            if (i == _selectedIndex) {
              dx = _slideDir * (1 - t); // incoming: from the _slideDir side to 0
            } else if (i == _prevIndex && t < 1.0) {
              dx = -_slideDir * t; // outgoing: 0 → off the opposite side
            } else {
              dx = 2.0; // parked off-screen (clipped away, invisible)
            }
            return Positioned.fill(
              child: FractionalTranslation(
                translation: Offset(dx, 0),
                child: IgnorePointer(
                  ignoring: i != _selectedIndex,
                  // extendBody hands the body a bottom padding equal to the
                  // wheel's height, which every tab's SafeArea then turns
                  // into dead space — the bar ends up floating over nothing
                  // but the page's background. Dropping that inset lets the
                  // content actually run behind the (mostly transparent)
                  // wheel; each tab's own list padding keeps the last row
                  // clear of it.
                  child: MediaQuery.removePadding(
                    context: context,
                    removeBottom: true,
                    // The hidden tabs must not hold on to their 3D viewer's
                    // WebGL context (see Car3DViewer), so mark them inactive.
                    child: TickerMode(enabled: i == _selectedIndex, child: screens[i]),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
