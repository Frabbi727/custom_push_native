import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:flutter/services.dart';

import 'custom_push_native_method_channel.dart';

abstract class CustomPushNativePlatform extends PlatformInterface {
  /// Constructs a CustomPushNativePlatform.
  CustomPushNativePlatform() : super(token: _token);

  static final Object _token = Object();

  static CustomPushNativePlatform _instance = MethodChannelCustomPushNative();

  /// The default instance of [CustomPushNativePlatform] to use.
  ///
  /// Defaults to [MethodChannelCustomPushNative].
  static CustomPushNativePlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [CustomPushNativePlatform] when
  /// they register themselves.
  static set instance(CustomPushNativePlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }

  Future<void> initialize(Map<String, dynamic> params) {
    throw UnimplementedError('initialize() has not been implemented.');
  }

  Future<String?> getToken() {
    throw UnimplementedError('getToken() has not been implemented.');
  }

  Future<void> requestPermissions() {
    throw UnimplementedError('requestPermissions() has not been implemented.');
  }

  Future<bool> areNotificationsEnabled() {
    throw UnimplementedError('areNotificationsEnabled() has not been implemented.');
  }

  Future<void> setBadgeCount(int count) {
    throw UnimplementedError('setBadgeCount() has not been implemented.');
  }

  Future<int> getBadgeCount() {
    throw UnimplementedError('getBadgeCount() has not been implemented.');
  }

  Future<void> clearAllNotifications() {
    throw UnimplementedError('clearAllNotifications() has not been implemented.');
  }

  Future<void> cancelNotification(String notificationId) {
    throw UnimplementedError('cancelNotification() has not been implemented.');
  }

  Future<void> showLocalNotification(Map<String, dynamic> params) {
    throw UnimplementedError('showLocalNotification() has not been implemented.');
  }

  Future<String> getCurrentAppState() {
    throw UnimplementedError('getCurrentAppState() has not been implemented.');
  }

  Future<void> createNotificationChannel(Map<String, dynamic> params) {
    throw UnimplementedError('createNotificationChannel() has not been implemented.');
  }

  Future<void> deleteNotificationChannel(String channelId) {
    throw UnimplementedError('deleteNotificationChannel() has not been implemented.');
  }

  Future<void> subscribeToTopic(String topic) {
    throw UnimplementedError('subscribeToTopic() has not been implemented.');
  }

  Future<void> unsubscribeFromTopic(String topic) {
    throw UnimplementedError('unsubscribeFromTopic() has not been implemented.');
  }

  Future<void> setAutoInitEnabled(bool enabled) {
    throw UnimplementedError('setAutoInitEnabled() has not been implemented.');
  }

  Future<void> deleteToken() {
    throw UnimplementedError('deleteToken() has not been implemented.');
  }

  Future<Map<String, dynamic>> getDeliveredNotifications() {
    throw UnimplementedError('getDeliveredNotifications() has not been implemented.');
  }

  Future<void> removeDeliveredNotification(String notificationId) {
    throw UnimplementedError('removeDeliveredNotification() has not been implemented.');
  }

  Future<void> removeAllDeliveredNotifications() {
    throw UnimplementedError('removeAllDeliveredNotifications() has not been implemented.');
  }

  void setMethodCallHandler(Future<dynamic> Function(MethodCall call) handler) {
    throw UnimplementedError('setMethodCallHandler() has not been implemented.');
  }
}
