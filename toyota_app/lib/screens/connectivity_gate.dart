import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'offline_connection_screen.dart';

/// Gates a destination screen behind a connectivity check: shown ahead of
/// first-run onboarding (which opens with a video and later needs the
/// network for a real vehicle connection) and again after the splash screen
/// for returning users, so an offline device sees the same "No Connection"
/// screen used elsewhere instead of a flow it can't finish.
class ConnectivityGate extends StatefulWidget {
  final Widget child;

  const ConnectivityGate({super.key, required this.child});

  @override
  State<ConnectivityGate> createState() => _ConnectivityGateState();
}

class _ConnectivityGateState extends State<ConnectivityGate> {
  bool? _online;
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  @override
  void initState() {
    super.initState();
    _check();
    // Recovers automatically if connectivity returns while this screen is
    // still showing, without requiring the user to tap Try Again.
    _subscription = Connectivity().onConnectivityChanged.listen((results) {
      final online = _isOnline(results);
      if (mounted && online != _online) setState(() => _online = online);
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  bool _isOnline(List<ConnectivityResult> results) =>
      results.any((r) => r != ConnectivityResult.none);

  Future<void> _check() async {
    try {
      final results = await Connectivity().checkConnectivity();
      if (mounted) setState(() => _online = _isOnline(results));
    } catch (_) {
      // Fail open: an undetectable connectivity state shouldn't block the
      // user from ever reaching the destination screen.
      if (mounted) setState(() => _online = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final online = _online;
    if (online == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primaryBlue),
        ),
      );
    }
    if (!online) {
      return OfflineConnectionScreen(onRetry: _check);
    }
    return widget.child;
  }
}
