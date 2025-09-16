# Custom Push Native

A comprehensive Flutter push notification plugin with native capabilities including badge management, app lifecycle handling, Firebase integration, and easy setup across all your Flutter apps.

## Features

- 🔔 **Complete Push Notification Support**: Handle notifications in foreground, background, and terminated states
- 📱 **Badge Count Management**: Full control over app icon badge counts on both platforms
- 🔄 **App Lifecycle Tracking**: Monitor app state changes (foreground/background/terminated)
- 🎯 **Notification Actions**: Support for custom action buttons on notifications
- 🖼️ **Rich Notifications**: Display images, custom sounds, and rich content
- 📢 **Topic Subscriptions**: Subscribe/unsubscribe to Firebase topics
- 🛠️ **Easy Integration**: Simple setup with comprehensive configuration options
- 🎨 **Custom Notification Channels**: Android notification channel management
- 🔍 **Notification History**: Track and manage delivered notifications
- ⚡ **Method Channels**: Efficient native communication

## Supported Platforms

- ✅ Android (API 24+)
- ✅ iOS (13.0+)

## Installation

Add this to your package's `pubspec.yaml` file:

```yaml
dependencies:
  custom_push_native: ^0.0.1
```

Then run:

```bash
flutter pub get
```

## Setup

### Android Setup

1. **Add Firebase Configuration**
   - Download `google-services.json` from the Firebase Console
   - Place it in `android/app/google-services.json`

2. **Update `android/build.gradle`**:
```gradle
buildscript {
    dependencies {
        classpath 'com.google.gms:google-services:4.3.15'
    }
}
```

3. **Update `android/app/build.gradle`**:
```gradle
apply plugin: 'com.google.gms.google-services'

android {
    compileSdk 34

    defaultConfig {
        minSdk 24
        targetSdk 34
    }
}

dependencies {
    implementation 'com.google.firebase:firebase-messaging:24.1.0'
}
```

4. **Add Permissions** to `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.WAKE_LOCK" />
<uses-permission android:name="android.permission.VIBRATE" />
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />

<application>
    <!-- Add this service for Firebase messaging -->
    <service
        android:name="com.custompush.custom_push_native.PushNotificationService"
        android:exported="false">
        <intent-filter>
            <action android:name="com.google.firebase.MESSAGING_EVENT" />
        </intent-filter>
    </service>

    <!-- Add this receiver for notification actions -->
    <receiver
        android:name="com.custompush.custom_push_native.NotificationActionReceiver"
        android:exported="false" />
</application>
```

### iOS Setup

1. **Add Firebase Configuration**
   - Download `GoogleService-Info.plist` from the Firebase Console
   - Add it to `ios/Runner/GoogleService-Info.plist`

2. **Update `ios/Runner/Info.plist`**:
```xml
<key>UIBackgroundModes</key>
<array>
    <string>remote-notification</string>
    <string>background-fetch</string>
</array>
```

3. **Enable Push Notifications**
   - Open `ios/Runner.xcworkspace` in Xcode
   - Select your target → Signing & Capabilities
   - Add "Push Notifications" capability
   - Add "Background Modes" capability

4. **Configure AppDelegate** in `ios/Runner/AppDelegate.swift`:
```swift
import UIKit
import Flutter
import Firebase

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    FirebaseApp.configure()
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
```

## Basic Usage

### Initialize the Plugin

```dart
import 'package:custom_push_native/custom_push_native.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize the plugin
  await CustomPushNative.instance.initialize(
    onNotificationReceived: (notification) {
      print('Notification received: ${notification.title}');
    },
    onNotificationOpened: (notification) {
      print('Notification opened: ${notification.title}');
      // Handle navigation or other actions
    },
    onAppLifecycleChanged: (lifecycleState) {
      print('App state changed: ${lifecycleState.state}');
    },
    onActionPressed: (actionId, notification) {
      print('Action pressed: $actionId');
    },
    androidChannelId: 'your_channel_id',
    androidChannelName: 'Your App Notifications',
    androidChannelDescription: 'Notifications from your app',
  );

  runApp(MyApp());
}
```

### Request Permissions

```dart
// Request notification permissions
await CustomPushNative.instance.requestPermissions();

// Check if notifications are enabled
bool enabled = await CustomPushNative.instance.areNotificationsEnabled();
```

### Get FCM Token

```dart
String? token = await CustomPushNative.instance.getToken();
print('FCM Token: $token');
```

### Show Local Notifications

```dart
await CustomPushNative.instance.showLocalNotification(
  title: 'Hello World',
  body: 'This is a test notification',
  data: {'key': 'value'},
  actions: [
    PushNotificationAction(
      id: 'action1',
      title: 'Action 1',
    ),
    PushNotificationAction(
      id: 'action2',
      title: 'Dismiss',
      destructive: true,
    ),
  ],
  badgeCount: 1,
  imageUrl: 'https://example.com/image.png',
  priority: NotificationPriority.high,
);
```

### Manage Badge Count

```dart
// Set badge count
await CustomPushNative.instance.setBadgeCount(5);

// Get current badge count
int count = await CustomPushNative.instance.getBadgeCount();

// Clear badge
await CustomPushNative.instance.setBadgeCount(0);
```

### Topic Management

```dart
// Subscribe to a topic
await CustomPushNative.instance.subscribeToTopic('news');

// Unsubscribe from a topic
await CustomPushNative.instance.unsubscribeFromTopic('news');
```

### Notification Management

```dart
// Clear all notifications
await CustomPushNative.instance.clearAllNotifications();

// Cancel specific notification
await CustomPushNative.instance.cancelNotification('notification_id');

// Get delivered notifications (iOS only)
Map<String, dynamic> notifications =
    await CustomPushNative.instance.getDeliveredNotifications();
```

## Advanced Usage

### App Lifecycle Monitoring

The plugin automatically tracks app lifecycle changes:

```dart
CustomPushNative.instance.onAppLifecycleChanged.listen((lifecycleState) {
  switch (lifecycleState.state) {
    case AppState.foreground:
      print('App is in foreground');
      break;
    case AppState.background:
      print('App is in background');
      break;
    case AppState.terminated:
      print('App was terminated');
      break;
  }
});
```

### Custom Notification Channels (Android)

```dart
await CustomPushNative.instance.createNotificationChannel(
  channelId: 'important',
  channelName: 'Important Notifications',
  channelDescription: 'High priority notifications',
  priority: NotificationPriority.high,
  enableVibration: true,
  enableSound: true,
);
```

### Stream Listeners

```dart
// Listen to notifications
CustomPushNative.instance.onNotificationReceived.listen((notification) {
  // Handle notification
});

// Listen to action presses
CustomPushNative.instance.onActionPressed.listen((data) {
  String actionId = data['actionId'];
  PushNotification notification = data['notification'];
  // Handle action
});
```

## Notification Payload Format

### Firebase Cloud Messaging

When sending notifications via FCM, use this payload format:

```json
{
  "to": "FCM_TOKEN",
  "notification": {
    "title": "Notification Title",
    "body": "Notification Body",
    "image": "https://example.com/image.png"
  },
  "data": {
    "custom_key": "custom_value",
    "action_required": "true"
  },
  "android": {
    "notification": {
      "channel_id": "your_channel_id",
      "priority": "high",
      "sound": "default"
    }
  },
  "apns": {
    "payload": {
      "aps": {
        "sound": "default",
        "badge": 1
      }
    }
  }
}
```

## API Reference

### CustomPushNative

Main class for interacting with push notifications.

#### Methods

- `initialize()` - Initialize the plugin with callbacks
- `requestPermissions()` - Request notification permissions
- `areNotificationsEnabled()` - Check if notifications are enabled
- `getToken()` - Get FCM registration token
- `showLocalNotification()` - Show a local notification
- `setBadgeCount(int count)` - Set app icon badge count
- `getBadgeCount()` - Get current badge count
- `subscribeToTopic(String topic)` - Subscribe to FCM topic
- `unsubscribeFromTopic(String topic)` - Unsubscribe from FCM topic
- `clearAllNotifications()` - Clear all notifications
- `cancelNotification(String id)` - Cancel specific notification
- `getCurrentAppState()` - Get current app state

### Models

#### PushNotification
Represents a push notification with all its properties.

#### PushNotificationAction
Represents an action button on a notification.

#### AppLifecycleState
Represents app lifecycle state changes.

### Enums

#### NotificationPriority
- `min`, `low`, `normal`, `high`, `max`

#### AppState
- `foreground`, `background`, `terminated`

## Troubleshooting

### Common Issues

1. **Notifications not appearing on Android**
   - Ensure you have the correct `google-services.json` file
   - Check that notification permissions are granted
   - Verify the notification channel is created

2. **iOS notifications not working**
   - Ensure `GoogleService-Info.plist` is added correctly
   - Check that push notifications capability is enabled
   - Verify APNS certificates in Firebase Console

3. **Badge count not updating**
   - On Android, badge count is handled differently by launchers
   - On iOS, ensure the app has notification permissions

### Debug Mode

Enable debug logging to troubleshoot issues:

```dart
await CustomPushNative.instance.setAutoInitEnabled(true);
```

## Example App

See the [example](example/) directory for a complete implementation demonstrating all features.

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support

For support, please open an issue on GitHub or contact the maintainers.