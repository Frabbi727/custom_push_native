import 'dart:async';
import 'package:flutter/services.dart';
import '../custom_push_native_platform_interface.dart';
import 'models/push_notification.dart';
import 'models/app_lifecycle_state.dart';
import 'models/push_notification_action.dart';
import 'enums/app_state.dart';
import 'enums/notification_priority.dart';

typedef NotificationCallback = void Function(PushNotification notification);
typedef AppLifecycleCallback = void Function(AppLifecycleState state);
typedef ActionCallback = void Function(String actionId, PushNotification notification);

class CustomPushNative {
  static CustomPushNative? _instance;
  static CustomPushNative get instance => _instance ??= CustomPushNative._();

  CustomPushNative._();

  final StreamController<PushNotification> _notificationController =
      StreamController<PushNotification>.broadcast();
  final StreamController<AppLifecycleState> _lifecycleController =
      StreamController<AppLifecycleState>.broadcast();
  final StreamController<Map<String, dynamic>> _actionController =
      StreamController<Map<String, dynamic>>.broadcast();

  bool _isInitialized = false;
  NotificationCallback? _onNotificationReceived;
  NotificationCallback? _onNotificationOpened;
  AppLifecycleCallback? _onAppLifecycleChanged;
  ActionCallback? _onActionPressed;

  Stream<PushNotification> get onNotificationReceived => _notificationController.stream;
  Stream<AppLifecycleState> get onAppLifecycleChanged => _lifecycleController.stream;
  Stream<Map<String, dynamic>> get onActionPressed => _actionController.stream;

  Future<void> initialize({
    NotificationCallback? onNotificationReceived,
    NotificationCallback? onNotificationOpened,
    AppLifecycleCallback? onAppLifecycleChanged,
    ActionCallback? onActionPressed,
    String? androidChannelId,
    String? androidChannelName,
    String? androidChannelDescription,
    bool enableVibration = true,
    bool enableSound = true,
    NotificationPriority defaultPriority = NotificationPriority.normal,
  }) async {
    if (_isInitialized) return;

    _onNotificationReceived = onNotificationReceived;
    _onNotificationOpened = onNotificationOpened;
    _onAppLifecycleChanged = onAppLifecycleChanged;
    _onActionPressed = onActionPressed;

    _setupMethodCallHandler();

    await CustomPushNativePlatform.instance.initialize({
      'androidChannelId': androidChannelId ?? 'default_channel',
      'androidChannelName': androidChannelName ?? 'Default Notifications',
      'androidChannelDescription': androidChannelDescription ?? 'Default notification channel',
      'enableVibration': enableVibration,
      'enableSound': enableSound,
      'defaultPriority': defaultPriority.value,
    });

    _isInitialized = true;
  }

  void _setupMethodCallHandler() {
    CustomPushNativePlatform.instance.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'onNotificationReceived':
          final notification = PushNotification.fromMap(
            Map<String, dynamic>.from(call.arguments),
          );
          _notificationController.add(notification);
          _onNotificationReceived?.call(notification);
          break;
        case 'onNotificationOpened':
          final notification = PushNotification.fromMap(
            Map<String, dynamic>.from(call.arguments),
          );
          _onNotificationOpened?.call(notification);
          break;
        case 'onAppLifecycleChanged':
          final lifecycleState = AppLifecycleState.fromMap(
            Map<String, dynamic>.from(call.arguments),
          );
          _lifecycleController.add(lifecycleState);
          _onAppLifecycleChanged?.call(lifecycleState);
          break;
        case 'onActionPressed':
          final data = Map<String, dynamic>.from(call.arguments);
          _actionController.add(data);
          final actionId = data['actionId'] as String;
          final notification = PushNotification.fromMap(data['notification']);
          _onActionPressed?.call(actionId, notification);
          break;
      }
    });
  }

  Future<String?> getToken() async {
    return await CustomPushNativePlatform.instance.getToken();
  }

  Future<void> requestPermissions() async {
    await CustomPushNativePlatform.instance.requestPermissions();
  }

  Future<bool> areNotificationsEnabled() async {
    return await CustomPushNativePlatform.instance.areNotificationsEnabled();
  }

  Future<void> setBadgeCount(int count) async {
    await CustomPushNativePlatform.instance.setBadgeCount(count);
  }

  Future<int> getBadgeCount() async {
    return await CustomPushNativePlatform.instance.getBadgeCount();
  }

  Future<void> clearAllNotifications() async {
    await CustomPushNativePlatform.instance.clearAllNotifications();
  }

  Future<void> cancelNotification(String notificationId) async {
    await CustomPushNativePlatform.instance.cancelNotification(notificationId);
  }

  Future<void> showLocalNotification({
    required String title,
    required String body,
    String? notificationId,
    Map<String, dynamic>? data,
    String? imageUrl,
    String? sound,
    NotificationPriority priority = NotificationPriority.normal,
    List<PushNotificationAction>? actions,
    int? badgeCount,
    bool autoCancel = true,
  }) async {
    await CustomPushNativePlatform.instance.showLocalNotification({
      'title': title,
      'body': body,
      'notificationId': notificationId ?? DateTime.now().millisecondsSinceEpoch.toString(),
      'data': data,
      'imageUrl': imageUrl,
      'sound': sound,
      'priority': priority.value,
      'actions': actions?.map((action) => action.toMap()).toList(),
      'badgeCount': badgeCount,
      'autoCancel': autoCancel,
    });
  }

  Future<AppState> getCurrentAppState() async {
    final state = await CustomPushNativePlatform.instance.getCurrentAppState();
    return AppState.fromValue(state);
  }

  Future<void> createNotificationChannel({
    required String channelId,
    required String channelName,
    String? channelDescription,
    NotificationPriority priority = NotificationPriority.normal,
    bool enableVibration = true,
    bool enableSound = true,
  }) async {
    await CustomPushNativePlatform.instance.createNotificationChannel({
      'channelId': channelId,
      'channelName': channelName,
      'channelDescription': channelDescription,
      'priority': priority.value,
      'enableVibration': enableVibration,
      'enableSound': enableSound,
    });
  }

  Future<void> deleteNotificationChannel(String channelId) async {
    await CustomPushNativePlatform.instance.deleteNotificationChannel(channelId);
  }

  Future<void> subscribeToTopic(String topic) async {
    await CustomPushNativePlatform.instance.subscribeToTopic(topic);
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    await CustomPushNativePlatform.instance.unsubscribeFromTopic(topic);
  }

  Future<void> setAutoInitEnabled(bool enabled) async {
    await CustomPushNativePlatform.instance.setAutoInitEnabled(enabled);
  }

  Future<void> deleteToken() async {
    await CustomPushNativePlatform.instance.deleteToken();
  }

  Future<Map<String, dynamic>> getDeliveredNotifications() async {
    return await CustomPushNativePlatform.instance.getDeliveredNotifications();
  }

  Future<void> removeDeliveredNotification(String notificationId) async {
    await CustomPushNativePlatform.instance.removeDeliveredNotification(notificationId);
  }

  Future<void> removeAllDeliveredNotifications() async {
    await CustomPushNativePlatform.instance.removeAllDeliveredNotifications();
  }

  void dispose() {
    _notificationController.close();
    _lifecycleController.close();
    _actionController.close();
    _isInitialized = false;
  }
}