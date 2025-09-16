import UIKit
import UserNotifications
import FirebaseMessaging
import Flutter

class PushNotificationService {
    private var channel: FlutterMethodChannel?

    func initialize(channel: FlutterMethodChannel) {
        self.channel = channel
    }

    func showLocalNotification(params: [String: Any], completion: @escaping (Error?) -> Void) {
        let title = params["title"] as? String ?? ""
        let body = params["body"] as? String ?? ""
        let notificationId = params["notificationId"] as? String ?? UUID().uuidString
        let imageUrl = params["imageUrl"] as? String
        let sound = params["sound"] as? String
        let actions = params["actions"] as? [[String: Any]]
        let badgeCount = params["badgeCount"] as? Int

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body

        if let badgeCount = badgeCount {
            content.badge = NSNumber(value: badgeCount)
        }

        if let sound = sound, !sound.isEmpty {
            if sound == "default" {
                content.sound = .default
            } else {
                content.sound = UNNotificationSound(named: UNNotificationSoundName(rawValue: sound))
            }
        } else {
            content.sound = .default
        }

        content.userInfo = params

        // Handle actions
        if let actions = actions, !actions.isEmpty {
            var notificationActions: [UNNotificationAction] = []

            for action in actions {
                guard let actionId = action["id"] as? String,
                      let actionTitle = action["title"] as? String else { continue }

                let destructive = action["destructive"] as? Bool ?? false
                let options: UNNotificationActionOptions = destructive ? [.destructive] : []

                let notificationAction = UNNotificationAction(
                    identifier: actionId,
                    title: actionTitle,
                    options: options
                )
                notificationActions.append(notificationAction)
            }

            let category = UNNotificationCategory(
                identifier: "CustomPushNativeCategory",
                actions: notificationActions,
                intentIdentifiers: [],
                options: []
            )

            UNUserNotificationCenter.current().setNotificationCategories([category])
            content.categoryIdentifier = "CustomPushNativeCategory"
        }

        // Handle image
        if let imageUrl = imageUrl, !imageUrl.isEmpty {
            loadImage(from: imageUrl) { [weak self] attachment in
                if let attachment = attachment {
                    content.attachments = [attachment]
                }
                self?.scheduleNotification(with: content, identifier: notificationId, completion: completion)
            }
        } else {
            scheduleNotification(with: content, identifier: notificationId, completion: completion)
        }
    }

    private func scheduleNotification(with content: UNNotificationContent, identifier: String, completion: @escaping (Error?) -> Void) {
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: nil)

        UNUserNotificationCenter.current().add(request) { error in
            DispatchQueue.main.async {
                completion(error)
            }
        }
    }

    private func loadImage(from urlString: String, completion: @escaping (UNNotificationAttachment?) -> Void) {
        guard let url = URL(string: urlString) else {
            completion(nil)
            return
        }

        URLSession.shared.downloadTask(with: url) { location, response, error in
            guard let location = location, error == nil else {
                completion(nil)
                return
            }

            let fileManager = FileManager.default
            let documentsPath = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
            let destinationURL = documentsPath.appendingPathComponent(url.lastPathComponent)

            do {
                if fileManager.fileExists(atPath: destinationURL.path) {
                    try fileManager.removeItem(at: destinationURL)
                }
                try fileManager.moveItem(at: location, to: destinationURL)

                let attachment = try UNNotificationAttachment(identifier: UUID().uuidString, url: destinationURL, options: nil)
                completion(attachment)
            } catch {
                completion(nil)
            }
        }.resume()
    }

    func createNotificationData(from notification: UNNotification, appState: String) -> [String: Any] {
        let content = notification.request.content
        return [
            "title": content.title,
            "body": content.body,
            "data": content.userInfo,
            "notificationId": notification.request.identifier,
            "sound": content.sound?.description ?? "",
            "priority": 0,
            "autoCancel": true,
            "appState": appState,
            "receivedAt": Int64(Date().timeIntervalSince1970 * 1000)
        ]
    }

    func createNotificationDataFromUserInfo(_ userInfo: [String: AnyObject], appState: String) -> [String: Any] {
        let aps = userInfo["aps"] as? [String: AnyObject] ?? [:]
        let alert = aps["alert"] as? [String: AnyObject] ?? [:]

        let title = alert["title"] as? String ?? ""
        let body = alert["body"] as? String ?? ""

        return [
            "title": title,
            "body": body,
            "data": userInfo,
            "notificationId": UUID().uuidString,
            "sound": aps["sound"] as? String ?? "",
            "priority": 0,
            "autoCancel": true,
            "appState": appState,
            "receivedAt": Int64(Date().timeIntervalSince1970 * 1000)
        ]
    }
}