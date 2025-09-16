enum AppState {
  foreground,
  background,
  terminated;

  String get value {
    switch (this) {
      case AppState.foreground:
        return 'foreground';
      case AppState.background:
        return 'background';
      case AppState.terminated:
        return 'terminated';
    }
  }

  static AppState fromValue(String value) {
    switch (value) {
      case 'foreground':
        return AppState.foreground;
      case 'background':
        return AppState.background;
      case 'terminated':
        return AppState.terminated;
      default:
        return AppState.foreground;
    }
  }
}