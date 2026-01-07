import Foundation
import UserNotifications

enum NotificationManager {
    static let pomodoroDoneID = "kissfocus.pomodoro.done"

    static func requestAuthorization() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    static func schedulePhaseEnd(title: String, body: String, fireDate: Date, sound: Bool) async {
        await cancelAll()

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = sound ? .default : nil

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(1, fireDate.timeIntervalSinceNow), repeats: false)
        let req = UNNotificationRequest(identifier: pomodoroDoneID, content: content, trigger: trigger)

        do {
            try await UNUserNotificationCenter.current().add(req)
        } catch {
            // ignore
        }
    }

    static func cancelAll() async {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [pomodoroDoneID])
    }
}


