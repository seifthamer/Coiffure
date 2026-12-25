import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../router/app_router.dart';
import '../auth/auth_controller.dart';
import 'chat_realtime.dart';
import 'chat_repository.dart';
import 'push_notifications.dart';

const _channel = AndroidNotificationDetails(
  'chat_messages',
  'Messages',
  channelDescription: 'New chat messages',
  importance: Importance.high,
  priority: Priority.high,
  category: AndroidNotificationCategory.message,
);

bool get _supported =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

String _notice(ChatMessage message) {
  if (message.text.trim().isNotEmpty) return message.text;
  final code = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  if (message.kind == 'image') {
    return code == 'ar' ? 'صورة' : 'Photo';
  }
  if (message.kind == 'voice' || message.kind == 'audio') {
    return code == 'ar'
        ? 'رسالة صوتية'
        : code == 'en'
        ? 'Voice message'
        : 'Message vocal';
  }
  if (message.kind == 'file') {
    final name = message.attachment?.name ?? '';
    return name.isEmpty ? message.text : name;
  }
  return message.text;
}

/// Shows a system notification for each incoming chat message, except for
/// the conversation already on screen, and opens that chat on tap.
///
/// When Firebase push is configured, this only covers the app in the
/// foreground and FCM covers background and closed. Without Firebase it also
/// covers the app while it lingers in the background.
class ChatNotifications {
  ChatNotifications(this._ref);

  final Ref _ref;
  final _plugin = FlutterLocalNotificationsPlugin();
  StreamSubscription<IncomingChatMessage>? _subscription;
  var _ready = false;

  Future<void> start() async {
    if (!_supported) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) =>
          openChat(response.payload),
    );
    // FCM posts background notifications on this channel too, so it must
    // exist before the first push arrives.
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            'chat_messages',
            'Messages',
            description: 'New chat messages',
            importance: Importance.high,
          ),
        );
    _ready = true;
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp == true) {
      openChat(launch?.notificationResponse?.payload);
    }
  }

  Future<void> requestPermission() async {
    if (!_ready) return;
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    await _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  void listenTo(ChatRealtime? realtime) {
    _subscription?.cancel();
    _subscription = realtime?.messages.listen(_onMessage);
  }

  Future<void> _onMessage(IncomingChatMessage incoming) async {
    if (!_ready) return;
    final me = _ref.read(authControllerProvider).user?.id;
    if (incoming.message.senderId == me) return;
    if (_ref.read(activeChatProvider) == incoming.bookingId) return;
    final foreground =
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    // In the background FCM delivers the same message; avoid a duplicate.
    if (!foreground && _ref.read(pushNotificationsProvider).enabled) return;
    final title = incoming.message.senderName.isNotEmpty
        ? incoming.message.senderName
        : incoming.bookingCode;
    await _plugin.show(
      id: incoming.bookingId.hashCode & 0x7fffffff,
      title: title,
      body: _notice(incoming.message),
      notificationDetails: const NotificationDetails(
        android: _channel,
        iOS: DarwinNotificationDetails(),
      ),
      payload: incoming.bookingId,
    );
  }

  Future<void> clearFor(String bookingId) async {
    if (!_ready) return;
    await _plugin.cancel(id: bookingId.hashCode & 0x7fffffff);
  }

  void openChat(String? bookingId) {
    if (bookingId == null || bookingId.isEmpty) return;
    // Wait for the session to be restored so the router lets the route in.
    void go() => _ref.read(appRouterProvider).push('/chat/$bookingId');
    if (_ref.read(authControllerProvider).isAuthenticated) {
      go();
      return;
    }
    late final ProviderSubscription<bool> sub;
    sub = _ref.listen<bool>(
      authControllerProvider.select((auth) => auth.isAuthenticated),
      (_, signedIn) {
        if (!signedIn) return;
        sub.close();
        go();
      },
    );
  }

  void dispose() => _subscription?.cancel();
}

/// Watch this once near the app root to turn chat notifications on.
final chatNotificationsProvider = Provider<ChatNotifications>((ref) {
  final notifications = ChatNotifications(ref);
  unawaited(notifications.start());
  ref.read(pushNotificationsProvider).onOpenChat = notifications.openChat;
  ref.listen<ChatRealtime?>(chatRealtimeProvider, (_, realtime) {
    notifications.listenTo(realtime);
    if (realtime != null) unawaited(notifications.requestPermission());
  }, fireImmediately: true);
  ref.onDispose(notifications.dispose);
  return notifications;
});
