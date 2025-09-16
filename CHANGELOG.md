## 0.0.1

### Initial Release

A comprehensive Flutter push notification plugin with native capabilities.

#### Features
* Complete push notification support for foreground, background, and terminated app states
* Badge count management for both Android and iOS
* App lifecycle state tracking and monitoring
* Custom notification actions with callback handling
* Rich notifications with images, sounds, and custom content
* Firebase Cloud Messaging (FCM) integration
* Topic subscription and management
* Custom notification channels (Android)
* Notification history tracking and management
* Easy initialization with comprehensive configuration options

#### Platform Support
* Android (API 24+) with Firebase messaging
* iOS (13.0+) with APNS via Firebase

#### Core APIs
* `CustomPushNative.instance.initialize()` - Initialize plugin with callbacks
* `requestPermissions()` - Request notification permissions
* `getToken()` - Get FCM registration token
* `showLocalNotification()` - Display local notifications
* `setBadgeCount()` / `getBadgeCount()` - Badge management
* `subscribeToTopic()` / `unsubscribeFromTopic()` - Topic management
* `clearAllNotifications()` - Clear all notifications
* App lifecycle callbacks for foreground/background state changes

#### Developer Experience
* Comprehensive example app demonstrating all features
* Detailed documentation with setup instructions
* TypeScript-style Dart API with proper error handling
* Stream-based event system for real-time updates
