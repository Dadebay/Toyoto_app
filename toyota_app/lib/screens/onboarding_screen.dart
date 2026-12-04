import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';

import '../l10n/strings.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/bottom_nav_shell.dart';
import '../widgets/looping_video_background.dart';

const _overviewImageAsset = 'assets/images/onboarding/carcare_overview.webp';

/// First-run intro flow, shown once ahead of the main tab shell:
/// intro video -> value-proposition overview -> language selection, then
/// straight into the app.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  @override
  void initState() {
    super.initState();
    // Warms the image cache well before the overview page is reached so it
    // never pops in; harmless to start early since onboarding only ever runs
    // after the app's own startup path has already completed.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        precacheImage(const AssetImage(_overviewImageAsset), context);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    _controller.animateToPage(page, duration: const Duration(milliseconds: 520), curve: Curves.easeInOutCubic);
  }

  void _finish(BuildContext context) {
    context.read<AppState>().completeOnboarding();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const BottomNavShell()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: PageView(
        controller: _controller,
        onPageChanged: (i) => setState(() => _index = i),
        children: [
          _IntroVideoPage(active: _index == 0, onContinue: () => _goTo(1), onSkip: () => _finish(context)),
          _OverviewPage(controller: _controller, pageIndex: 1, onBack: () => _goTo(0), onContinue: () => _goTo(2), onSkip: () => _finish(context)),
          _LanguagePage(controller: _controller, pageIndex: 2, onBack: () => _goTo(1), onContinue: () => _finish(context), onSkip: () => _finish(context)),
        ],
      ),
    );
  }
}

class _IntroVideoPage extends StatelessWidget {
  final bool active;
  final VoidCallback onContinue;
  final VoidCallback onSkip;

  const _IntroVideoPage({required this.active, required this.onContinue, required this.onSkip});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Semantics(
          label: context.tr('onboarding_video_semantic_label'),
          child: active ? const LoopingVideoBackground(assetPath: 'assets/videos/onboarding.mp4', fit: BoxFit.cover, muted: false) : const ColoredBox(color: AppColors.background),
        ),
        SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 8, 20, 0),
                  child: _SkipButton(onTap: onSkip),
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                // Same mechanism the tab shell uses to pause the 3D viewer
                // off-screen: mutes the glow's ticker once this page is no
                // longer the visible one, instead of pulsing forever.
                child: TickerMode(
                  enabled: active,
                  child: _LedGlowButton(onPressed: onContinue, label: context.tr('onboarding_continue')),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LanguagePage extends StatelessWidget {
  final PageController controller;
  final int pageIndex;
  final VoidCallback onBack;
  final VoidCallback onContinue;
  final VoidCallback onSkip;

  const _LanguagePage({required this.controller, required this.pageIndex, required this.onBack, required this.onContinue, required this.onSkip});

  static const _selectable = [AppLanguage.en, AppLanguage.ru, AppLanguage.tr, AppLanguage.tk];

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final tablet = context.isTablet;
    final current = appState.language;

    return SafeArea(
      child: Column(
        children: [
          _TopBar(onBack: onBack, onSkip: onSkip),
          Expanded(
            // Centered when it fits; a scrollable min-height wrapper lets it
            // scroll instead of overflowing on small phones or with large
            // accessibility text sizes, where four language cards can
            // exceed the available height.
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: tablet ? 80 : 28),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _FocusTransition(
                            controller: controller,
                            pageIndex: pageIndex,
                            slide: 24,
                            child: Text(
                              context.tr('onboarding_language_title'),
                              textAlign: TextAlign.center,
                              style: TextStyle(color: AppColors.textPrimary, fontSize: tablet ? 26 : 22, fontWeight: FontWeight.w800),
                            ),
                          ),
                          const SizedBox(height: 10),
                          _FocusTransition(
                            controller: controller,
                            pageIndex: pageIndex,
                            slide: 34,
                            child: Text(
                              context.tr('onboarding_language_body'),
                              textAlign: TextAlign.center,
                              style: TextStyle(color: AppColors.textSecondary, fontSize: tablet ? 15 : 13.5, height: 1.4),
                            ),
                          ),
                          const SizedBox(height: 32),
                          // Each card trails the one above it, so the list
                          // cascades in rather than arriving as one slab.
                          ..._selectable.asMap().entries.map((entry) {
                            final lang = entry.value;
                            final selected = lang == current;
                            return _FocusTransition(
                              controller: controller,
                              pageIndex: pageIndex,
                              slide: 44 + entry.key * 12,
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 14),
                                child: Semantics(
                                  button: true,
                                  selected: selected,
                                  label: lang.label,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(AppRadius.card),
                                    onTap: () => appState.setLanguage(lang),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 220),
                                      curve: Curves.easeOut,
                                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                                      decoration: BoxDecoration(
                                        color: selected ? AppColors.primaryBlue.withValues(alpha: 0.12) : AppColors.card,
                                        borderRadius: BorderRadius.circular(AppRadius.card),
                                        border: Border.all(color: selected ? AppColors.primaryBlue : AppColors.divider, width: selected ? 2 : 1),
                                      ),
                                      child: Row(
                                        children: [
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(6),
                                            child: SizedBox(
                                              width: tablet ? 36 : 30,
                                              height: tablet ? 27 : 22.5,
                                              child: SvgPicture.asset(lang.flagAsset, fit: BoxFit.cover),
                                            ),
                                          ),
                                          const SizedBox(width: 14),
                                          Expanded(
                                            child: Text(
                                              lang.label,
                                              style: TextStyle(color: AppColors.textPrimary, fontSize: tablet ? 18 : 16, fontWeight: FontWeight.w700),
                                            ),
                                          ),
                                          HugeIcon(
                                            icon: selected ? HugeIcons.strokeRoundedCheckmarkCircle02 : HugeIcons.strokeRoundedCircle,
                                            color: selected ? AppColors.primaryBlue : AppColors.divider,
                                            size: 24,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(tablet ? 80 : 24, 0, tablet ? 80 : 24, 24),
            child: _FocusTransition(
              controller: controller,
              pageIndex: pageIndex,
              slide: 100,
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(onPressed: onContinue, child: Text(context.tr('onboarding_continue'))),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewPage extends StatefulWidget {
  final PageController controller;
  final int pageIndex;
  final VoidCallback onBack;
  final VoidCallback onContinue;
  final VoidCallback onSkip;

  const _OverviewPage({required this.controller, required this.pageIndex, required this.onBack, required this.onContinue, required this.onSkip});

  @override
  State<_OverviewPage> createState() => _OverviewPageState();
}

class _OverviewPageState extends State<_OverviewPage> {
  @override
  Widget build(BuildContext context) {
    final tablet = context.isTablet;
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    // Full-bleed background rather than a boxed illustration: only its
    // horizontal parallax offset animates here, so a stray fade doesn't
    // flash the backdrop every rebuild while swiping.
    Widget background = AnimatedBuilder(
      animation: widget.controller,
      builder: (context, child) {
        double parallax = 0;
        if (!reduceMotion && widget.controller.hasClients) {
          final page = widget.controller.page ?? widget.pageIndex.toDouble();
          parallax = (page - widget.pageIndex).clamp(-1.0, 1.0) * -32;
        }
        return Transform.translate(offset: Offset(parallax, 0), child: child);
      },
      child: Semantics(
        image: true,
        label: context.tr('onboarding_overview_image_semantic_label'),
        child: Image.asset(_overviewImageAsset, fit: BoxFit.cover, filterQuality: FilterQuality.high),
      ),
    );

    // Each line trails the one above it so the block rises into place in a
    // cascade. Driven by the page controller rather than a one-shot
    // `.animate()`, which would fire on first build — long before this page
    // is ever scrolled into view — and never replay on a revisit.
    final textBlock = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FocusTransition(
          controller: widget.controller,
          pageIndex: widget.pageIndex,
          slide: 26,
          child: Text(
            context.tr('onboarding_overview_title'),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.white, fontSize: tablet ? 26 : 21, fontWeight: FontWeight.w800, height: 1.25),
          ),
        ),
        const SizedBox(height: 10),
        _FocusTransition(
          controller: widget.controller,
          pageIndex: widget.pageIndex,
          slide: 38,
          child: Text(
            context.tr('onboarding_overview_body'),
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.78), fontSize: tablet ? 15.5 : 13.5, height: 1.4),
          ),
        ),
        const SizedBox(height: 16),
        _FocusTransition(controller: widget.controller, pageIndex: widget.pageIndex, slide: 50, child: const _PageDots(current: 1, count: 3)),
        const SizedBox(height: 18),
        _FocusTransition(
          controller: widget.controller,
          pageIndex: widget.pageIndex,
          slide: 62,
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(onPressed: widget.onContinue, child: Text(context.tr('onboarding_continue'))),
          ),
        ),
      ],
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AppColors.background),
        ClipRect(child: background),
        // Bottom-anchored scrim only, so the text stays legible without
        // covering the upper/middle portion of the illustration.
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.transparent, AppColors.background], stops: [0, 0.5, 0.92]),
          ),
        ),
        SafeArea(
          child: Column(
            children: [
              _TopBar(onBack: widget.onBack, onSkip: widget.onSkip),
              const Spacer(),
              Padding(padding: EdgeInsets.fromLTRB(tablet ? 80 : 24, 0, tablet ? 80 : 24, 24), child: textBlock),
            ],
          ),
        ),
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onSkip;

  const _TopBar({required this.onBack, required this.onSkip});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 12, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Semantics(
            button: true,
            label: context.tr('onboarding_back'),
            child: TextButton(
              onPressed: onBack,
              child: Text(
                context.tr('onboarding_back'),
                style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          _SkipButton(onTap: onSkip),
        ],
      ),
    );
  }
}

class _SkipButton extends StatelessWidget {
  final VoidCallback onTap;

  const _SkipButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: context.tr('onboarding_skip'),
      child: TextButton(
        onPressed: onTap,
        child: Text(
          context.tr('onboarding_skip'),
          style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  final int current;
  final int count;

  const _PageDots({required this.current, required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final selected = i == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: selected ? 22 : 7,
          height: 7,
          decoration: BoxDecoration(color: selected ? AppColors.primaryBlue : AppColors.divider, borderRadius: BorderRadius.circular(4)),
        );
      }),
    );
  }
}

/// Fades and lifts its child into place as its page scrolls into focus.
///
/// Driven by the shared [PageController] rather than a one-shot entry
/// animation, so the motion tracks a drag frame-for-frame, reverses when the
/// user swipes back mid-gesture, and replays every time the page is
/// revisited. Give siblings different [slide] distances to stagger them.
class _FocusTransition extends StatelessWidget {
  final PageController controller;
  final int pageIndex;

  /// How far, in logical pixels, the child travels up into place.
  final double slide;
  final Widget child;

  const _FocusTransition({required this.controller, required this.pageIndex, required this.child, this.slide = 36});

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) return child;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        var page = pageIndex.toDouble();
        // `page` throws before the viewport has been laid out, so fall back
        // to the resting position until dimensions exist.
        if (controller.hasClients && controller.position.haveDimensions) {
          page = controller.page ?? page;
        }
        final distance = (page - pageIndex).abs().clamp(0.0, 1.0);
        final t = Curves.easeOut.transform(1 - distance);
        return Opacity(
          opacity: t,
          child: Transform.translate(offset: Offset(0, (1 - t) * slide), child: child),
        );
      },
      child: child,
    );
  }
}

/// The intro page's Continue button, glassy over the video with a soft
/// pulsing blue glow — like an LED — around its edge. Falls back to a
/// steady (non-pulsing) glow when reduced motion is requested.
class _LedGlowButton extends StatefulWidget {
  final VoidCallback onPressed;
  final String label;

  const _LedGlowButton({required this.onPressed, required this.label});

  @override
  State<_LedGlowButton> createState() => _LedGlowButtonState();
}

class _LedGlowButtonState extends State<_LedGlowButton> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Fully transparent fill on purpose — the video must read through the
  // button untinted. Only the border and a tight, close-hugging shadow
  // pulse, so the light runs along the edge rather than filling it.
  Widget _buttonAt(double t) {
    final borderColor = Color.lerp(AppColors.primaryBlue.withValues(alpha: 0.55), AppColors.primaryBlue, t)!;
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppRadius.button), color: Colors.transparent),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: widget.onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            elevation: 0,
            side: BorderSide(color: borderColor, width: 1.5),
          ),
          child: Text(widget.label),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    if (reduceMotion) return _buttonAt(1);

    return AnimatedBuilder(animation: _controller, builder: (context, _) => _buttonAt(_controller.value));
  }
}
