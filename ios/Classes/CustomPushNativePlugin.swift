import Flutter
import UIKit
import UserNotifications
import FirebaseMessaging

public class CustomPushNativePlugin: NSObject, FlutterPlugin {
    private var channel: FlutterMethodChannel?
    private var badgeCount: Int = 0
    private let pushNotificationService = PushNotificationService()

    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "custom_push_native", binaryMessenger: registrar.messenger())
        let instance = CustomPushNativePlugin()
        instance.channel = channel
        registrar.addMethodCallDelegate(instance, channel: channel)
        registrar.addApplicationDelegate(instance)
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "getPlatformVersion":
            result("iOS " + UIDevice.current.systemVersion)

        case "initialize":
            handleInitialize(call: call, result: result)

        case "getToken":
            handleGetToken(result: result)

        case "requestPermissions":
            handleRequestPermissions(result: result)

        case "areNotificationsEnabled":
            handleAreNotificationsEnabled(result: result)

        case "setBadgeCount":
            handleSetBadgeCount(call: call, result: result)

        case "getBadgeCount":
            handleGetBadgeCount(result: result)

        case "clearAllNotifications":
            handleClearAllNotifications(result: result)

        case "cancelNotification":
            handleCancelNotification(call: call, result: result)

        case "showLocalNotification":
            handleShowLocalNotification(call: call, result: result)

        case "getCurrentAppState":
            handleGetCurrentAppState(result: result)

        case "createNotificationChannel":
            // iOS doesn't have channels, but we acknowledge the call
            result(nil)

        case "deleteNotificationChannel":
            // iOS doesn't have channels, but we acknowledge the call
            result(nil)

        case "subscribeToTopic":
            handleSubscribeToTopic(call: call, result: result)

        case "unsubscribeFromTopic":
            handleUnsubscribeFromTopic(call: call, result: result)

        case "setAutoInitEnabled":
            handleSetAutoInitEnabled(call: call, result: result)

        case "deleteToken":
            handleDeleteToken(result: result)

        case "getDeliveredNotifications":
            handleGetDeliveredNotifications(result: result)

        case "removeDeliveredNotification":
            handleRemoveDeliveredNotification(call: call, result: result)

        case "removeAllDeliveredNotifications":
            handleRemoveAllDeliveredNotifications(result: result)

        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private func handleInitialize(call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let channel = self.channel else {
            result(FlutterError(code: "CHANNEL_ERROR", message: "Channel not available", details: nil))
            return
        }

        pushNotificationService.initialize(channel: channel)

        // Setup notification center delegate
        UNUserNotificationCenter.current().delegate = self

        // Setup Firebase delegate
        Messaging.messaging().delegate = self

        result(nil)
    }

    private func handleGetToken(result: @escaping FlutterResult) {
        Messaging.messaging().token { token, error in
            if let error = error {
                result(FlutterError(code: "TOKEN_ERROR", message: error.localizedDescription, details: nil))
            } else {
                result(token)
            }
        }
    }

    private func handleRequestPermissions(result: @escaping FlutterResult) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            DispatchQueue.main.async {
                if let error = error {
                    result(FlutterError(code: "PERMISSION_ERROR", message: error.localizedDescription, details: nil))
                } else {
                    result(granted)
                }
            }
        }
    }

    private func handleAreNotificationsEnabled(result: @escaping FlutterResult) {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                result(settings.authorizationStatus == .authorized)
            }
        }
    }

    private func handleSetBadgeCount(call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
              let count = args["count"] as? Int else {
            result(FlutterError(code: "INVALID_ARGS", message: "Invalid arguments", details: nil))
            return
        }

        badgeCount = count
        DispatchQueue.main.async {
            UIApplication.shared.applicationIconBadgeNumber = count
        }
        result(nil)
    }

    private func handleGetBadgeCount(result: @escaping FlutterResult) {
        DispatchQueue.main.async {
            result(UIApplication.shared.applicationIconBadgeNumber)
        }
    }

    private func handleClearAllNotifications(result: @escaping FlutterResult) {
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
        result(nil)
    }

    private func handleCancelNotification(call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
              let notificationId = args["notificationId"] as? String else {
            result(FlutterError(code: "INVALID_ARGS", message: "Invalid arguments", details: nil))
            return
        }

        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [notificationId])
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [notificationId])
        result(nil)
    }

    private func handleShowLocalNotification(call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any] else {
            result(FlutterError(code: "INVALID_ARGS", message: "Invalid arguments", details: nil))
            return
        }

        pushNotificationService.showLocalNotification(params: args) { error in
            if let error = error {
                result(FlutterError(code: "NOTIFICATION_ERROR", message: error.localizedDescription, details: nil))
            } else {
                result(nil)
            }
        }
    }

    private func handleGetCurrentAppState(result: @escaping FlutterResult) {
        DispatchQueue.main.async {
            let state = UIApplication.shared.applicationState
            switch state {
            case .active:
                result("foreground")
            case .background:
                result("background")
            case .inactive:
                result("background")
            @unknown default:
                result("background")
            }
        }
    }

    private func handleSubscribeToTopic(call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
              let topic = args["topic"] as? String else {
            result(FlutterError(code: "INVALID_ARGS", message: "Topic is required", details: nil))
            return
        }

        Messaging.messaging().subscribe(toTopic: topic) { error in
            if let error = error {
                result(FlutterError(code: "TOPIC_ERROR", message: error.localizedDescription, details: nil))
            } else {
                result(nil)
            }
        }
    }

    private func handleUnsubscribeFromTopic(call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
              let topic = args["topic"] as? String else {
            result(FlutterError(code: "INVALID_ARGS", message: "Topic is required", details: nil))
            return
        }

        Messaging.messaging().unsubscribe(fromTopic: topic) { error in
            if let error = error {
                result(FlutterError(code: "TOPIC_ERROR", message: error.localizedDescription, details: nil))
            } else {
                result(nil)
            }
        }
    }

    private func handleSetAutoInitEnabled(call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
              let enabled = args["enabled"] as? Bool else {
            result(FlutterError(code: "INVALID_ARGS", message: "Invalid arguments", details: nil))
            return
        }

        Messaging.messaging().isAutoInitEnabled = enabled
        result(nil)
    }

    private func handleDeleteToken(result: @escaping FlutterResult) {
        Messaging.messaging().deleteToken { error in
            if let error = error {
                result(FlutterError(code: "TOKEN_ERROR", message: error.localizedDescription, details: nil))
            } else {
                result(nil)
            }
        }
    }

    private func handleGetDeliveredNotifications(result: @escaping FlutterResult) {
        UNUserNotificationCenter.current().getDeliveredNotifications { notifications in
            let notificationData = notifications.map { notification -> [String: Any] in
                return [
                    "identifier": notification.request.identifier,
                    "title": notification.request.content.title,
                    "body": notification.request.content.body,
                    "userInfo": notification.request.content.userInfo
                ]
            }
            result(["notifications": notificationData])
        }
    }

    private func handleRemoveDeliveredNotification(call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
              let notificationId = args["notificationId"] as? String else {
            result(FlutterError(code: "INVALID_ARGS", message: "Invalid arguments", details: nil))
            return
        }

        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [notificationId])
        result(nil)
    }

    private func handleRemoveAllDeliveredNotifications(result: @escaping FlutterResult) {
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
        result(nil)
    }
}

// MARK: - UNUserNotificationCenterDelegate
extension CustomPushNativePlugin: UNUserNotificationCenterDelegate {
    public func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {

        let notificationData = pushNotificationService.createNotificationData(from: notification, appState: "foreground")
        channel?.invokeMethod("onNotificationReceived", arguments: notificationData)

        completionHandler([.banner, .sound, .badge])
    }

    public func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {

        let notificationData = pushNotificationService.createNotificationData(from: response.notification, appState: "background")

        if response.actionIdentifier == UNNotificationDefaultActionIdentifier {
            channel?.invokeMethod("onNotificationOpened", arguments: notificationData)
        } else {
            let actionData: [String: Any] = [
                "actionId": response.actionIdentifier,
                "notification": notificationData,
                "timestamp": Int64(Date().timeIntervalSince1970 * 1000)
            ]
            channel?.invokeMethod("onActionPressed", arguments: actionData)
        }

        completionHandler()
    }
}

// MARK: - MessagingDelegate
extension CustomPushNativePlugin: MessagingDelegate {
    public func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        guard let token = fcmToken else { return }

        let data: [String: Any] = [
            "token": token,
            "timestamp": Int64(Date().timeIntervalSince1970 * 1000)
        ]
        channel?.invokeMethod("onTokenRefresh", arguments: data)
    }
}

// MARK: - UIApplicationDelegate
extension CustomPushNativePlugin: UIApplicationDelegate {
    public func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {

        // Handle notification when app is launched from terminated state
        if let notificationOption = launchOptions?[.remoteNotification] as? [String: AnyObject] {
            let notificationData = pushNotificationService.createNotificationDataFromUserInfo(notificationOption, appState: "terminated")

            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.channel?.invokeMethod("onNotificationOpened", arguments: notificationData)
            }
        }

        return true
    }

    public func applicationDidBecomeActive(_ application: UIApplication) {
        let data: [String: Any] = [
            "state": "foreground",
            "timestamp": Int64(Date().timeIntervalSince1970 * 1000)
        ]
        channel?.invokeMethod("onAppLifecycleChanged", arguments: data)
    }

    public func applicationDidEnterBackground(_ application: UIApplication) {
        let data: [String: Any] = [
            "state": "background",
            "timestamp": Int64(Date().timeIntervalSince1970 * 1000)
        ]
        channel?.invokeMethod("onAppLifecycleChanged", arguments: data)
    }
}