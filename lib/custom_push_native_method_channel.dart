import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'custom_push_native_platform_interface.dart';

/// An implementation of [CustomPushNativePlatform] that uses method channels.
class MethodChannelCustomPushNative extends CustomPushNativePlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('custom_push_native');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }

  @override
  Future<void> initialize(Map<String, dynamic> params) async {
    await methodChannel.invokeMethod('initialize', params);
  }

  @override
  Future<String?> getToken() async {
    return await methodChannel.invokeMethod<String>('getToken');
  }

  @override
  Future<void> requestPermissions() async {
    await methodChannel.invokeMethod('requestPermissions');
  }

  @override
  Future<bool> areNotificationsEnabled() async {
    final result = await methodChannel.invokeMethod<bool>('areNotificationsEnabled');
    return result ?? false;
  }

  @override
  Future<void> setBadgeCount(int count) async {
    await methodChannel.invokeMethod('setBadgeCount', {'count': count});
  }

  @override
  Future<int> getBadgeCount() async {
    final result = await methodChannel.invokeMethod<int>('getBadgeCount');
    return result ?? 0;
  }

  @override
  Future<void> clearAllNotifications() async {
    await methodChannel.invokeMethod('clearAllNotifications');
  }

  @override
  Future<void> cancelNotification(String notificationId) async {
    await methodChannel.invokeMethod('cancelNotification', {'notificationId': notificationId});
  }

  @override
  Future<void> showLocalNotification(Map<String, dynamic> params) async {
    await methodChannel.invokeMethod('showLocalNotification', params);
  }

  @override
  Future<String> getCurrentAppState() async {
    final result = await methodChannel.invokeMethod<String>('getCurrentAppState');
    return result ?? 'foreground';
  }

  @override
  Future<void> createNotificationChannel(Map<String, dynamic> params) async {
    await methodChannel.invokeMethod('createNotificationChannel', params);
  }

  @override
  Future<void> deleteNotificationChannel(String channelId) async {
    await methodChannel.invokeMethod('deleteNotificationChannel', {'channelId': channelId});
  }

  @override
  Future<void> subscribeToTopic(String topic) async {
    await methodChannel.invokeMethod('subscribeToTopic', {'topic': topic});
  }

  @override
  Future<void> unsubscribeFromTopic(String topic) async {
    await methodChannel.invokeMethod('unsubscribeFromTopic', {'topic': topic});
  }

  @override
  Future<void> setAutoInitEnabled(bool enabled) async {
    await methodChannel.invokeMethod('setAutoInitEnabled', {'enabled': enabled});
  }

  @override
  Future<void> deleteToken() async {
    await methodChannel.invokeMethod('deleteToken');
  }

  @override
  Future<Map<String, dynamic>> getDeliveredNotifications() async {
    final result = await methodChannel.invokeMethod<Map<Object?, Object?>>('getDeliveredNotifications');
    return Map<String, dynamic>.from(result ?? {});
  }

  @override
  Future<void> removeDeliveredNotification(String notificationId) async {
    await methodChannel.invokeMethod('removeDeliveredNotification', {'notificationId': notificationId});
  }

  @override
  Future<void> removeAllDeliveredNotifications() async {
    await methodChannel.invokeMethod('removeAllDeliveredNotifications');
  }

  @override
  void setMethodCallHandler(Future<dynamic> Function(MethodCall call) handler) {
    methodChannel.setMethodCallHandler(handler);
  }
}
