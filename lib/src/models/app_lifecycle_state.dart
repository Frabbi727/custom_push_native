import '../enums/app_state.dart';

class AppLifecycleState {
  final AppState state;
  final DateTime timestamp;
  final Map<String, dynamic>? additionalData;

  const AppLifecycleState({
    required this.state,
    required this.timestamp,
    this.additionalData,
  });

  factory AppLifecycleState.fromMap(Map<String, dynamic> map) {
    return AppLifecycleState(
      state: AppState.fromValue(map['state'] ?? 'foreground'),
      timestamp: DateTime.fromMillisecondsSinceEpoch(
        map['timestamp'] ?? DateTime.now().millisecondsSinceEpoch,
      ),
      additionalData: map['additionalData'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'state': state.value,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'additionalData': additionalData,
    };
  }

  @override
  String toString() {
    return 'AppLifecycleState(state: $state, timestamp: $timestamp)';
  }
}