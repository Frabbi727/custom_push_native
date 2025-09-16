class PushNotificationAction {
  final String id;
  final String title;
  final String? icon;
  final bool destructive;

  const PushNotificationAction({
    required this.id,
    required this.title,
    this.icon,
    this.destructive = false,
  });

  factory PushNotificationAction.fromMap(Map<String, dynamic> map) {
    return PushNotificationAction(
      id: map['id'] as String,
      title: map['title'] as String,
      icon: map['icon'] as String?,
      destructive: map['destructive'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'icon': icon,
      'destructive': destructive,
    };
  }

  @override
  String toString() {
    return 'PushNotificationAction(id: $id, title: $title, destructive: $destructive)';
  }
}