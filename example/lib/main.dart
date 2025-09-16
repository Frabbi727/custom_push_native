import 'package:flutter/material.dart';
import 'dart:async';
import 'package:custom_push_native/custom_push_native.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String _token = 'Not available';
  String _lastNotification = 'None';
  String _appState = 'Unknown';
  int _badgeCount = 0;
  bool _notificationsEnabled = false;
  final List<String> _notificationHistory = [];

  @override
  void initState() {
    super.initState();
    _initializePlugin();
  }

  Future<void> _initializePlugin() async {
    try {
      await CustomPushNative.instance.initialize(
        onNotificationReceived: (notification) {
          setState(() {
            _lastNotification = '${notification.title}: ${notification.body}';
            _notificationHistory.insert(0,
              '[${notification.appState.value}] ${notification.title}: ${notification.body}');
          });
          _showSnackBar('Notification received: ${notification.title}');
        },
        onNotificationOpened: (notification) {
          setState(() {
            _lastNotification = 'OPENED: ${notification.title}: ${notification.body}';
          });
          _showSnackBar('Notification opened: ${notification.title}');
        },
        onAppLifecycleChanged: (lifecycleState) {
          setState(() {
            _appState = lifecycleState.state.value;
          });
        },
        onActionPressed: (actionId, notification) {
          _showSnackBar('Action pressed: $actionId for ${notification.title}');
        },
        androidChannelId: 'demo_channel',
        androidChannelName: 'Demo Notifications',
        androidChannelDescription: 'Notifications for the demo app',
      );

      await _requestPermissions();
      await _getToken();
      await _checkNotificationStatus();
    } catch (e) {
      _showSnackBar('Initialization failed: $e');
    }
  }

  Future<void> _requestPermissions() async {
    try {
      await CustomPushNative.instance.requestPermissions();
      await _checkNotificationStatus();
    } catch (e) {
      _showSnackBar('Permission request failed: $e');
    }
  }

  Future<void> _getToken() async {
    try {
      final token = await CustomPushNative.instance.getToken();
      setState(() {
        _token = token ?? 'Failed to get token';
      });
    } catch (e) {
      setState(() {
        _token = 'Error: $e';
      });
    }
  }

  Future<void> _checkNotificationStatus() async {
    try {
      final enabled = await CustomPushNative.instance.areNotificationsEnabled();
      final currentBadge = await CustomPushNative.instance.getBadgeCount();
      final currentAppState = await CustomPushNative.instance.getCurrentAppState();

      setState(() {
        _notificationsEnabled = enabled;
        _badgeCount = currentBadge;
        _appState = currentAppState.value;
      });
    } catch (e) {
      _showSnackBar('Status check failed: $e');
    }
  }

  Future<void> _showLocalNotification() async {
    try {
      await CustomPushNative.instance.showLocalNotification(
        title: 'Test Notification',
        body: 'This is a test notification from the example app',
        data: {'test': 'data', 'timestamp': DateTime.now().toIso8601String()},
        actions: [
          PushNotificationAction(
            id: 'action1',
            title: 'Action 1',
          ),
          PushNotificationAction(
            id: 'action2',
            title: 'Action 2',
            destructive: true,
          ),
        ],
        badgeCount: _badgeCount + 1,
      );
      _showSnackBar('Local notification sent');
    } catch (e) {
      _showSnackBar('Failed to show notification: $e');
    }
  }

  Future<void> _setBadgeCount(int count) async {
    try {
      await CustomPushNative.instance.setBadgeCount(count);
      setState(() {
        _badgeCount = count;
      });
      _showSnackBar('Badge count set to $count');
    } catch (e) {
      _showSnackBar('Failed to set badge count: $e');
    }
  }

  Future<void> _clearAllNotifications() async {
    try {
      await CustomPushNative.instance.clearAllNotifications();
      _showSnackBar('All notifications cleared');
    } catch (e) {
      _showSnackBar('Failed to clear notifications: $e');
    }
  }

  Future<void> _subscribeToTopic() async {
    try {
      await CustomPushNative.instance.subscribeToTopic('demo_topic');
      _showSnackBar('Subscribed to demo_topic');
    } catch (e) {
      _showSnackBar('Failed to subscribe to topic: $e');
    }
  }

  Future<void> _unsubscribeFromTopic() async {
    try {
      await CustomPushNative.instance.unsubscribeFromTopic('demo_topic');
      _showSnackBar('Unsubscribed from demo_topic');
    } catch (e) {
      _showSnackBar('Failed to unsubscribe from topic: $e');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Custom Push Native Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Custom Push Native Demo'),
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoCard('App Status', [
                'App State: $_appState',
                'Notifications Enabled: $_notificationsEnabled',
                'Badge Count: $_badgeCount',
              ]),
              const SizedBox(height: 16),
              _buildInfoCard('FCM Token', [_token]),
              const SizedBox(height: 16),
              _buildInfoCard('Last Notification', [_lastNotification]),
              const SizedBox(height: 16),
              _buildButtonsSection(),
              const SizedBox(height: 16),
              _buildBadgeSection(),
              const SizedBox(height: 16),
              _buildTopicSection(),
              const SizedBox(height: 16),
              _buildNotificationHistory(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(String title, List<String> info) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...info.map((text) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2.0),
              child: Text(text),
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildButtonsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Actions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8.0,
              runSpacing: 8.0,
              children: [
                ElevatedButton(
                  onPressed: _requestPermissions,
                  child: const Text('Request Permissions'),
                ),
                ElevatedButton(
                  onPressed: _getToken,
                  child: const Text('Get Token'),
                ),
                ElevatedButton(
                  onPressed: _showLocalNotification,
                  child: const Text('Show Local Notification'),
                ),
                ElevatedButton(
                  onPressed: _clearAllNotifications,
                  child: const Text('Clear All Notifications'),
                ),
                ElevatedButton(
                  onPressed: _checkNotificationStatus,
                  child: const Text('Refresh Status'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadgeSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Badge Management',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                ElevatedButton(
                  onPressed: () => _setBadgeCount(_badgeCount + 1),
                  child: const Text('Increment Badge'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => _setBadgeCount(0),
                  child: const Text('Clear Badge'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => _setBadgeCount(5),
                  child: const Text('Set Badge to 5'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopicSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Topic Management',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                ElevatedButton(
                  onPressed: _subscribeToTopic,
                  child: const Text('Subscribe to Topic'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _unsubscribeFromTopic,
                  child: const Text('Unsubscribe from Topic'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationHistory() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Notification History',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                if (_notificationHistory.isNotEmpty)
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _notificationHistory.clear();
                      });
                    },
                    child: const Text('Clear'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (_notificationHistory.isEmpty)
              const Text('No notifications received yet')
            else
              ...(_notificationHistory.take(10).map((notification) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2.0),
                child: Text(
                  notification,
                  style: const TextStyle(fontSize: 12),
                ),
              ))),
          ],
        ),
      ),
    );
  }
}