import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/services/providers.dart';
import '../../firebase_options.dart';
import '../config/environment.dart';
import '../routing/app_router.dart';

const orderNotificationsEnabledKey = 'order_notifications_enabled';
const _registeredTokenKey = 'order_notifications_token';
const _websiteOrderMessageType = 'website_order';
const _websiteOrdersRoute = '/website-orders';

// Must match the channelId the backend sends (pushNotification.service.js).
const _websiteOrdersChannel = AndroidNotificationChannel(
  'website_orders',
  'طلبات الموقع',
  description: 'إشعارات الطلبات الجديدة من الموقع',
  importance: Importance.high,
);

var _firebaseReady = false;

/// Initializes Firebase on Android. Never throws: the app must start without push.
Future<void> initializeFirebase() async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    _firebaseReady = true;
  } catch (error) {
    debugPrint('[push] Firebase initialization failed: $error');
  }
}

bool get _pushAvailable =>
    _firebaseReady && Environment.notificationsApiKey.isNotEmpty;

class OrderNotificationsPermissionDenied implements Exception {}

class OrderNotificationsState {
  const OrderNotificationsState({
    required this.enabled,
    this.available = false,
    this.busy = false,
  });
  final bool enabled;
  final bool available;
  final bool busy;

  OrderNotificationsState copyWith({bool? enabled, bool? busy}) =>
      OrderNotificationsState(
        enabled: enabled ?? this.enabled,
        available: available,
        busy: busy ?? this.busy,
      );
}

/// New website order notifications for this device.
///
/// Android displays FCM notification messages itself while the app is in the
/// background or terminated, so no background message handler is registered;
/// foreground messages are shown with flutter_local_notifications.
///
/// Uses the FCM registration token APIs (getToken, onTokenRefresh,
/// deleteToken). They are deprecated in favor of register()/onRegistered,
/// which return a Firebase Installation ID instead of a registration token,
/// and the backend's firebase-admin sendEachForMulticast only accepts
/// registration tokens.
class OrderNotificationsNotifier extends Notifier<OrderNotificationsState> {
  OrderNotificationsNotifier([this.initialEnabled = true]);

  final bool initialEnabled;
  final _localNotifications = FlutterLocalNotificationsPlugin();
  final _subscriptions = <StreamSubscription<Object?>>[];
  Future<void> _pending = Future.value();
  var _started = false;

  @override
  OrderNotificationsState build() {
    ref.onDispose(() {
      for (final subscription in _subscriptions) {
        subscription.cancel();
      }
      _subscriptions.clear();
      _started = false;
    });
    return OrderNotificationsState(
      enabled: initialEnabled,
      available: _pushAvailable,
    );
  }

  /// Called once after runApp. Never throws.
  Future<void> start() async {
    if (_started) return;
    _started = true;
    if (!_firebaseReady) return;
    if (Environment.notificationsApiKey.isEmpty) {
      debugPrint(
        '[push] NOTIFICATIONS_API_KEY dart-define is missing; '
        'order notifications are disabled.',
      );
      return;
    }

    try {
      await _localNotifications.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
        onDidReceiveNotificationResponse: (response) =>
            _openWebsiteOrders(response.payload),
      );
      await _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(_websiteOrdersChannel);

      final messaging = FirebaseMessaging.instance;
      _subscriptions
        ..add(FirebaseMessaging.onMessage.listen(_showForegroundNotification))
        ..add(
          FirebaseMessaging.onMessageOpenedApp.listen(
            (message) => _openWebsiteOrders(message.data['type'] as String?),
          ),
        )
        ..add(
          // ignore: deprecated_member_use
          messaging.onTokenRefresh.listen(
            (token) => _enqueue(() => _onTokenRefresh(token)),
          ),
        );

      // The app was launched by tapping a notification while terminated.
      final initialMessage = await messaging.getInitialMessage();
      final launchDetails = await _localNotifications
          .getNotificationAppLaunchDetails();
      final launchType = initialMessage != null
          ? initialMessage.data['type'] as String?
          : (launchDetails?.didNotificationLaunchApp ?? false)
          ? launchDetails?.notificationResponse?.payload
          : null;
      if (launchType != null) {
        unawaited(
          SchedulerBinding.instance.endOfFrame.then(
            (_) => _openWebsiteOrders(launchType),
          ),
        );
      }

      // Re-register on every start so failed registrations recover and
      // lastSeenAt stays fresh; retry a pending unregister otherwise.
      await _enqueue(
        state.enabled ? _registerOnStart : _retryPendingUnregister,
      );
    } catch (error) {
      debugPrint('[push] Failed to start order notifications: $error');
    }
  }

  /// Turns order notifications on or off for this device.
  ///
  /// Enabling throws [OrderNotificationsPermissionDenied] or an API error.
  /// Disabling always succeeds locally; a failed backend call is retried on
  /// the next start.
  Future<void> setEnabled(bool enabled) => _enqueue(() async {
    if (!state.available) return;
    state = state.copyWith(busy: true);
    try {
      if (enabled) {
        await _register();
        await _saveEnabled(true);
      } else {
        await _saveEnabled(false);
        await _retryPendingUnregister();
        // Stops FCM delivery even if the backend call failed; the backend
        // drops the dead token on its next send.
        try {
          // ignore: deprecated_member_use
          await FirebaseMessaging.instance.deleteToken();
        } catch (error) {
          debugPrint('[push] Failed to delete FCM token: $error');
        }
      }
    } finally {
      state = state.copyWith(busy: false);
    }
  });

  Future<void> _register() async {
    final settings = await FirebaseMessaging.instance.requestPermission();
    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      throw OrderNotificationsPermissionDenied();
    }
    // ignore: deprecated_member_use
    final token = await FirebaseMessaging.instance.getToken();
    if (token == null || token.isEmpty) {
      throw StateError('FCM token is not available');
    }
    await _registerToken(token);
  }

  Future<void> _registerToken(String token) async {
    await ref.read(apiServiceProvider).registerNotificationDevice(token);
    await (await SharedPreferences.getInstance()).setString(
      _registeredTokenKey,
      token,
    );
  }

  Future<void> _registerOnStart() async {
    try {
      await _register();
    } on OrderNotificationsPermissionDenied {
      await _saveEnabled(false);
      await _retryPendingUnregister();
    } catch (error) {
      debugPrint('[push] Device registration failed, retrying next start: $error');
    }
  }

  Future<void> _onTokenRefresh(String token) async {
    if (!state.enabled) return;
    try {
      await _registerToken(token);
    } catch (error) {
      debugPrint('[push] Refreshed token registration failed: $error');
    }
  }

  Future<void> _retryPendingUnregister() async {
    final preferences = await SharedPreferences.getInstance();
    final token = preferences.getString(_registeredTokenKey);
    if (token == null) return;
    try {
      await ref.read(apiServiceProvider).unregisterNotificationDevice(token);
      await preferences.remove(_registeredTokenKey);
    } catch (error) {
      debugPrint('[push] Device unregister failed, retrying next start: $error');
    }
  }

  Future<void> _saveEnabled(bool enabled) async {
    state = state.copyWith(enabled: enabled);
    await (await SharedPreferences.getInstance()).setBool(
      orderNotificationsEnabledKey,
      enabled,
    );
  }

  Future<void> _showForegroundNotification(RemoteMessage message) async {
    if (!state.enabled) return;
    final notification = message.notification;
    final orderId = message.data['orderId'] as String?;
    try {
      await _localNotifications.show(
        id: (orderId ?? message.messageId ?? '').hashCode & 0x7fffffff,
        title: notification?.title ?? 'طلب جديد من الموقع',
        body: notification?.body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _websiteOrdersChannel.id,
            _websiteOrdersChannel.name,
            channelDescription: _websiteOrdersChannel.description,
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
        ),
        payload: message.data['type'] as String?,
      );
    } catch (error) {
      debugPrint('[push] Failed to show foreground notification: $error');
    }
  }

  void _openWebsiteOrders(String? messageType) {
    if (messageType != _websiteOrderMessageType) return;
    appRouter.go(_websiteOrdersRoute);
  }

  // Serializes registration work so start-up, token refresh, and the toggle
  // never race each other.
  Future<void> _enqueue(Future<void> Function() action) {
    final next = _pending.then((_) => action());
    _pending = next.catchError((Object _) {});
    return next;
  }
}

final orderNotificationsProvider =
    NotifierProvider<OrderNotificationsNotifier, OrderNotificationsState>(
      OrderNotificationsNotifier.new,
    );
