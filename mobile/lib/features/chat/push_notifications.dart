import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/dio_client.dart';
import '../auth/auth_controller.dart';

/// Firebase Cloud Messaging: delivers chat notifications when the app is in
/// the background or closed. Live delivery while the app is open stays on
/// Socket.IO (see chat_notifications.dart).
///
/// Turns itself off when Firebase is not configured (no
/// google-services.json / GoogleService-Info.plist), so the app still runs.
class PushNotifications {
  PushNotifications(this._ref);

  final Ref _ref;
  var _enabled = false;
  String? _token;
  String? _registeredFor;
  StreamSubscription<String>? _refresh;
  StreamSubscription<RemoteMessage>? _opened;

  /// Called with the booking id when the user taps a push.
  void Function(String bookingId)? onOpenChat;

  bool get enabled => _enabled;

  Future<void> start() async {
    final mobile =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    if (!mobile) return;
    try {
      if (Firebase.apps.isEmpty) await Firebase.initializeApp();
    } catch (error) {
      debugPrint('Push off: Firebase is not configured ($error)');
      return;
    }
    _enabled = true;
    final messaging = FirebaseMessaging.instance;
    // In the foreground the socket already shows the message.
    await messaging.setForegroundNotificationPresentationOptions(
      alert: false,
      badge: true,
      sound: false,
    );
    _opened = FirebaseMessaging.onMessageOpenedApp.listen(_handleOpen);
    final initial = await messaging.getInitialMessage();
    if (initial != null) _handleOpen(initial);
    // The FCM token API is deprecated in favour of installation-id
    // registration, which is opt-in and needs a different server send. The
    // token API stays the default and works with firebase-admin multicast.
    // ignore: deprecated_member_use
    _refresh = messaging.onTokenRefresh.listen((token) {
      _token = token;
      _registeredFor = null;
      unawaited(syncRegistration());
    });
    await syncRegistration();
  }

  void _handleOpen(RemoteMessage message) {
    final bookingId = message.data['bookingId'];
    if (bookingId is String && bookingId.isNotEmpty) {
      onOpenChat?.call(bookingId);
    }
  }

  /// Registers this device for the signed-in user, once per user.
  Future<void> syncRegistration() async {
    if (!_enabled) return;
    final userId = _ref.read(authControllerProvider).user?.id;
    if (userId == null || userId == _registeredFor) return;
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(alert: true, badge: true, sound: true);
      // ignore: deprecated_member_use
      _token ??= await messaging.getToken();
      final token = _token;
      if (token == null || token.isEmpty) return;
      await _ref
          .read(dioProvider)
          .post<dynamic>(
            '/api/chat/devices',
            data: {
              'token': token,
              'platform': defaultTargetPlatform == TargetPlatform.iOS
                  ? 'ios'
                  : 'android',
            },
          );
      _registeredFor = userId;
    } catch (error) {
      debugPrint('Push registration failed: $error');
    }
  }

  /// Stops pushes to this device for the user who is signing out.
  Future<void> unregister() async {
    final token = _token;
    _registeredFor = null;
    if (!_enabled || token == null) return;
    await _ref
        .read(dioProvider)
        .delete<dynamic>('/api/chat/devices', data: {'token': token});
  }

  void dispose() {
    _refresh?.cancel();
    _opened?.cancel();
  }
}

final pushNotificationsProvider = Provider<PushNotifications>((ref) {
  final push = PushNotifications(ref);
  ref.read(logoutHooksProvider).hooks.add(push.unregister);
  ref.listen<String?>(
    authControllerProvider.select(
      (auth) => auth.isAuthenticated ? auth.user?.id : null,
    ),
    (_, userId) {
      if (userId != null) unawaited(push.syncRegistration());
    },
  );
  unawaited(push.start());
  ref.onDispose(push.dispose);
  return push;
});
