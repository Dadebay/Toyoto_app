import 'dart:io' show Platform;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:hugeicons/hugeicons.dart';

import '../firebase_options.dart';
import '../models/models.dart';
import 'local_notifications_service.dart';

/// Push notifications. `main()` calls [Firebase.initializeApp] before
/// [init] runs; the background handler runs in its own isolate though,
/// which doesn't share that state, so it guards its own init.
class FirebaseMessagingService {
  FirebaseMessagingService._();
  static final FirebaseMessagingService instance =
      FirebaseMessagingService._();

  /// Wired to [AppState.addNotification] from `main()` so a push that
  /// arrives in the foreground, or that the user tapped to open the app,
  /// lands on the Profile > Notifications screen — not just the system
  /// tray banner. Pushes that arrive while the app isn't running and are
  /// never tapped aren't recorded (would need the background isolate to
  /// persist them itself, which is out of scope here).
  void Function(AppNotification)? _onNotification;

  Future<void> init({void Function(AppNotification)? onNotification}) async {
    _onNotification = onNotification;
    await LocalNotificationsService.instance.init();
    await _requestPermission();
    // Firebase deliberately suppresses notification banners while an iOS app
    // is open unless these presentation options are set. This is independent
    // of the user's notification permission.
    if (Platform.isIOS) {
      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
            alert: true,
            badge: true,
            sound: true,
          );
    }
    // On iOS, APNs registration is initiated by the permission request. Get
    // the FCM token only afterwards, so it is correctly associated with the
    // APNs token before it is used by Firebase Console.
    await _printTokens();
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    FirebaseMessaging.onMessage.listen(_onForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_onMessageOpenedApp);
    final initialMessage = await FirebaseMessaging.instance
        .getInitialMessage();
    if (initialMessage != null) _onMessageOpenedApp(initialMessage);

    FirebaseMessaging.instance.onTokenRefresh.listen((token) {
      _debugPrintColored('FCM token refreshed: $token', _AnsiColor.cyan);
    });
  }

  Future<void> _printTokens() async {
    try {
      final fcmToken = await FirebaseMessaging.instance.getToken();
      _debugPrintColored('FCM token: $fcmToken', _AnsiColor.cyan);
    } catch (e) {
      _debugPrintColored('FCM token fetch failed: $e', _AnsiColor.red);
    }

    try {
      // iOS only — null on Android, and on iOS until the APNs handshake
      // completes (can take a beat right after a fresh install).
      final apnsToken = await FirebaseMessaging.instance.getAPNSToken();
      _debugPrintColored('APNS token: $apnsToken', _AnsiColor.magenta);
    } catch (e) {
      _debugPrintColored('APNS token fetch failed: $e', _AnsiColor.red);
    }
  }

  Future<void> _requestPermission() async {
    final settings = await FirebaseMessaging.instance.requestPermission();
    _debugPrintColored(
      'Push permission: ${settings.authorizationStatus.name}',
      settings.authorizationStatus == AuthorizationStatus.authorized ||
              settings.authorizationStatus == AuthorizationStatus.provisional
          ? _AnsiColor.cyan
          : _AnsiColor.red,
    );
  }

  void _onForegroundMessage(RemoteMessage message) {
    final notification = message.notification;
    // iOS now presents the remote message itself (configured in [init]). A
    // second local notification here would create duplicate banners.
    if (notification != null && !Platform.isIOS) {
      LocalNotificationsService.instance.showNotification(
        notification.title,
        notification.body,
        message.data.toString(),
      );
    }
    _recordNotification(message);
  }

  void _onMessageOpenedApp(RemoteMessage message) {
    debugPrint('Notification opened app: ${message.data}');
    _recordNotification(message);
  }

  /// [AppNotification] is normally authored once per language; a push only
  /// arrives in one, so the same string is used for all three — the
  /// notifications list just shows whatever the sender actually wrote.
  void _recordNotification(RemoteMessage message) {
    final notification = message.notification;
    final title = notification?.title ?? message.data['title']?.toString();
    final body = notification?.body ?? message.data['body']?.toString();
    if ((title == null || title.isEmpty) && (body == null || body.isEmpty)) {
      return;
    }
    _onNotification?.call(
      AppNotification(
        titleTk: title ?? '',
        titleEn: title ?? '',
        titleRu: title ?? '',
        bodyTk: body ?? '',
        bodyEn: body ?? '',
        bodyRu: body ?? '',
        icon: HugeIcons.strokeRoundedNotification03,
        time: message.sentTime ?? DateTime.now(),
      ),
    );
  }
}

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  }
}

/// ANSI colour codes — most terminals `flutter run` prints into (including
/// VS Code's and Android Studio's) render these, so the token lines jump
/// out instead of blending into the wall of platform log noise around them.
enum _AnsiColor {
  cyan('\x1B[36m'),
  magenta('\x1B[35m'),
  red('\x1B[31m');

  final String code;
  const _AnsiColor(this.code);
}

const _ansiReset = '\x1B[0m';

void _debugPrintColored(String message, _AnsiColor color) {
  debugPrint('${color.code}$message$_ansiReset');
}
