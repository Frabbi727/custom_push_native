import 'package:flutter/src/services/message_codec.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:custom_push_native/custom_push_native.dart';
import 'package:custom_push_native/custom_push_native_platform_interface.dart';
import 'package:custom_push_native/custom_push_native_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockCustomPushNativePlatform
    with MockPlatformInterfaceMixin
    implements CustomPushNativePlatform {

  @override
  Future<String?> getPlatformVersion() => Future.value('42');

  @override
  Future<bool> areNotificationsEnabled() {
    // TODO: implement areNotificationsEnabled
    throw UnimplementedError();
  }

  @override
  Future<void> cancelNotification(String notificationId) {
    // TODO: implement cancelNotification
    throw UnimplementedError();
  }

  @override
  Future<void> clearAllNotifications() {
    // TODO: implement clearAllNotifications
    throw UnimplementedError();
  }

  @override
  Future<void> createNotificationChannel(Map<String, dynamic> params) {
    // TODO: implement createNotificationChannel
    throw UnimplementedError();
  }

  @override
  Future<void> deleteNotificationChannel(String channelId) {
    // TODO: implement deleteNotificationChannel
    throw UnimplementedError();
  }

  @override
  Future<void> deleteToken() {
    // TODO: implement deleteToken
    throw UnimplementedError();
  }

  @override
  Future<int> getBadgeCount() {
    // TODO: implement getBadgeCount
    throw UnimplementedError();
  }

  @override
  Future<String> getCurrentAppState() {
    // TODO: implement getCurrentAppState
    throw UnimplementedError();
  }

  @override
  Future<Map<String, dynamic>> getDeliveredNotifications() {
    // TODO: implement getDeliveredNotifications
    throw UnimplementedError();
  }

  @override
  Future<String?> getToken() {
    // TODO: implement getToken
    throw UnimplementedError();
  }

  @override
  Future<void> initialize(Map<String, dynamic> params) {
    // TODO: implement initialize
    throw UnimplementedError();
  }

  @override
  Future<void> removeAllDeliveredNotifications() {
    // TODO: implement removeAllDeliveredNotifications
    throw UnimplementedError();
  }

  @override
  Future<void> removeDeliveredNotification(String notificationId) {
    // TODO: implement removeDeliveredNotification
    throw UnimplementedError();
  }

  @override
  Future<void> requestPermissions() {
    // TODO: implement requestPermissions
    throw UnimplementedError();
  }

  @override
  Future<void> setAutoInitEnabled(bool enabled) {
    // TODO: implement setAutoInitEnabled
    throw UnimplementedError();
  }

  @override
  Future<void> setBadgeCount(int count) {
    // TODO: implement setBadgeCount
    throw UnimplementedError();
  }

  @override
  void setMethodCallHandler(Future Function(MethodCall call) handler) {
    // TODO: implement setMethodCallHandler
  }

  @override
  Future<void> showLocalNotification(Map<String, dynamic> params) {
    // TODO: implement showLocalNotification
    throw UnimplementedError();
  }

  @override
  Future<void> subscribeToTopic(String topic) {
    // TODO: implement subscribeToTopic
    throw UnimplementedError();
  }

  @override
  Future<void> unsubscribeFromTopic(String topic) {
    // TODO: implement unsubscribeFromTopic
    throw UnimplementedError();
  }
}

void main() {
  final CustomPushNativePlatform initialPlatform = CustomPushNativePlatform.instance;

  test('$MethodChannelCustomPushNative is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelCustomPushNative>());
  });

  test('getPlatformVersion', () async {
    CustomPushNative customPushNativePlugin = CustomPushNative();
    MockCustomPushNativePlatform fakePlatform = MockCustomPushNativePlatform();
    CustomPushNativePlatform.instance = fakePlatform;

    expect(await customPushNativePlugin.getPlatformVersion(), '42');
  });
}
