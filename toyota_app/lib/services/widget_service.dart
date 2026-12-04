import 'package:flutter/services.dart';

/// Keeps the Android home-screen widget in sync without coupling the rest of
/// the Flutter UI to Android-only APIs. Calls are harmless no-ops on iOS.
abstract final class WidgetService {
  static const _channel = MethodChannel('com.dadebay.carcare/widget');

  static Future<void> syncSession({
    required bool signedIn,
    required bool locked,
  }) async {
    try {
      await _channel.invokeMethod<void>('syncWidgetSession', {
        'signedIn': signedIn,
        'locked': locked,
      });
    } on MissingPluginException {
      // Expected on platforms that do not provide an Android home widget.
    } on PlatformException {
      // Widget synchronization must never interrupt an in-app action.
    }
  }
}
