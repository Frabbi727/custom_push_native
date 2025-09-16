enum NotificationPriority {
  min,
  low,
  normal,
  high,
  max;

  int get value {
    switch (this) {
      case NotificationPriority.min:
        return -2;
      case NotificationPriority.low:
        return -1;
      case NotificationPriority.normal:
        return 0;
      case NotificationPriority.high:
        return 1;
      case NotificationPriority.max:
        return 2;
    }
  }

  static NotificationPriority fromValue(int value) {
    return NotificationPriority.values.firstWhere(
      (priority) => priority.value == value,
      orElse: () => NotificationPriority.normal,
    );
  }
}