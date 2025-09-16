import '../enums/notification_priority.dart';
import '../enums/app_state.dart';
import 'push_notification_action.dart';

class PushNotification {
  final String? title;
  final String? body;
  final Map<String, dynamic>? data;
  final String? notificationId;
  final String? channelId;
  final String? imageUrl;
  final String? sound;
  final NotificationPriority priority;
  final bool autoCancel;
  final int? badgeCount;
  final AppState appState;
  final DateTime receivedAt;
  final List<PushNotificationAction>? actions;

  const PushNotification({
    this.title,
    this.body,
    this.data,
    this.notificationId,
    this.channelId,
    this.imageUrl,
    this.sound,
    this.priority = NotificationPriority.normal,
    this.autoCancel = true,
    this.badgeCount,
    this.appState = AppState.foreground,
    required this.receivedAt,
    this.actions,
  });

  factory PushNotification.fromMap(Map<String, dynamic> map) {
    return PushNotification(
      title: map['title'] as String?,
      body: map['body'] as String?,
      data: map['data'] as Map<String, dynamic>?,
      notificationId: map['notificationId'] as String?,
      channelId: map['channelId'] as String?,
      imageUrl: map['imageUrl'] as String?,
      sound: map['sound'] as String?,
      priority: NotificationPriority.fromValue(map['priority'] ?? 0),
      autoCancel: map['autoCancel'] ?? true,
      badgeCount: map['badgeCount'] as int?,
      appState: AppState.fromValue(map['appState'] ?? 'foreground'),
      receivedAt: DateTime.fromMillisecondsSinceEpoch(
        map['receivedAt'] ?? DateTime.now().millisecondsSinceEpoch,
      ),
      actions: (map['actions'] as List<dynamic>?)
          ?.map((action) => PushNotificationAction.fromMap(action))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'body': body,
      'data': data,
      'notificationId': notificationId,
      'channelId': channelId,
      'imageUrl': imageUrl,
      'sound': sound,
      'priority': priority.value,
      'autoCancel': autoCancel,
      'badgeCount': badgeCount,
      'appState': appState.value,
      'receivedAt': receivedAt.millisecondsSinceEpoch,
      'actions': actions?.map((action) => action.toMap()).toList(),
    };
  }

  @override
  String toString() {
    return 'PushNotification(title: $title, body: $body, data: $data, appState: $appState)';
  }
}
