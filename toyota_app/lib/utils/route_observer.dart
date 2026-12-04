import 'package:flutter/material.dart';

/// Registered on [MaterialApp.navigatorObservers] in `main.dart`. Lets any
/// widget below a route (like [LoopingVideoBackground]) know when it's been
/// covered by a pushed route or uncovered again, since Navigator.push keeps
/// the previous screen mounted rather than disposing it.
final routeObserver = RouteObserver<PageRoute<dynamic>>();
