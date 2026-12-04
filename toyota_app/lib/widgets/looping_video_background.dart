import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../theme/app_theme.dart';
import '../utils/route_observer.dart';

/// Chrome-free video background used for onboarding and short product demos
/// (connected car, premium). Muted by default; pass [muted]: false where the
/// audio track itself matters. Handles the parts every caller would
/// otherwise duplicate: lazy asset init off the startup path, aspect-ratio
/// preserving fit, a dark fallback for load/error/reduced-motion states,
/// lifecycle-aware pause, and controller disposal.
class LoopingVideoBackground extends StatefulWidget {
  final String assetPath;
  final BoxFit fit;
  final bool loop;
  final bool muted;
  final Widget? fallback;
  final VoidCallback? onCompleted;

  /// Fill behind the video — matters when [fit] is [BoxFit.contain] and
  /// letterbox bars show, and as the default [fallback]. Should match the
  /// host screen's own background so the seam is invisible.
  final Color backgroundColor;

  const LoopingVideoBackground({
    super.key,
    required this.assetPath,
    this.fit = BoxFit.cover,
    this.loop = true,
    this.muted = true,
    this.fallback,
    this.onCompleted,
    this.backgroundColor = AppColors.background,
  });

  @override
  State<LoopingVideoBackground> createState() => _LoopingVideoBackgroundState();
}

class _LoopingVideoBackgroundState extends State<LoopingVideoBackground>
    with WidgetsBindingObserver, RouteAware {
  VideoPlayerController? _controller;
  bool _ready = false;
  bool _failed = false;
  bool _reduceMotion = false;
  bool _completedFired = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Deferred rather than awaited in initState so the first frame of the
    // host screen never waits on video decoding.
    _initialize();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.of(context).disableAnimations;
    final route = ModalRoute.of(context);
    if (route is PageRoute) routeObserver.subscribe(this, route);
  }

  Future<void> _initialize() async {
    final controller = VideoPlayerController.asset(widget.assetPath);
    try {
      await controller.initialize();
      if (!mounted) {
        controller.dispose();
        return;
      }
      await controller.setVolume(widget.muted ? 0 : 1);
      await controller.setLooping(widget.loop);
      controller.addListener(_onTick);
      setState(() {
        _controller = controller;
        _ready = true;
      });
      if (!_reduceMotion) {
        controller.play();
      }
    } catch (_) {
      controller.dispose();
      if (mounted) setState(() => _failed = true);
    }
  }

  void _onTick() {
    final controller = _controller;
    if (controller == null || widget.loop || _completedFired) return;
    final value = controller.value;
    if (value.isInitialized &&
        value.position >= value.duration &&
        value.duration > Duration.zero) {
      _completedFired = true;
      widget.onCompleted?.call();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (controller == null || !_ready) return;
    if (state == AppLifecycleState.resumed) {
      if (!_reduceMotion) controller.play();
    } else {
      controller.pause();
    }
  }

  // Navigator.push keeps this route (and this widget) mounted underneath
  // the new one instead of disposing it, so without this the video just
  // keeps decoding frames off-screen — wasted GPU/CPU work the user feels
  // as the app getting sluggish while any sub-page is open.
  @override
  void didPushNext() => _controller?.pause();

  @override
  void didPopNext() {
    if (!_reduceMotion) _controller?.play();
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    WidgetsBinding.instance.removeObserver(this);
    _controller?.removeListener(_onTick);
    _controller?.dispose();
    super.dispose();
  }

  Widget _fallback() =>
      widget.fallback ?? ColoredBox(color: widget.backgroundColor);

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (_failed || !_ready || controller == null) return _fallback();

    return ColoredBox(
      color: widget.backgroundColor,
      child: FittedBox(
        fit: widget.fit,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(
          width: controller.value.size.width,
          height: controller.value.size.height,
          child: VideoPlayer(controller),
        ),
      ),
    );
  }
}
