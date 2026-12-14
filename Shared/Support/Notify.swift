import Foundation
import UserNotifications

/// The protected channel. Duolingo's first law applies here with double force: never grow the
/// quantity, earn the timing. One notification a day — the morning the day opens. Nothing at
/// night, nothing when the person is quiet, nothing that smells like a casino re-engagement loop.
enum Notify {

    /// Asks once, in context, after the person has been told exactly what they will get.
    static func requestPermission() async -> Bool {
        let center = UNUserNotificationCenter.current()
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        if granted { scheduleMorning() }
        return granted
    }

    static var permissionGranted: Bool {
        get async {
            let settings = await UNUserNotificationCenter.current().notificationSettings()
            return settings.authorizationStatus == .authorized
        }
    }

    /// The one recurring notification: 09:00, the day is open, one tap to seal it.
    /// The copy is factual — no guilt, no desperation. The instrument does not beg.
    static func scheduleMorning() {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["zerobet.morning"])

        let content = UNMutableNotificationContent()
        content.title = String(localized: "The day is open.")
        content.body = String(localized: "One line, one tap: today you don't bet.")
        content.sound = nil

        var when = DateComponents()
        when.hour = 9
        when.minute = 0
        let trigger = UNCalendarNotificationTrigger(dateMatching: when, repeats: true)
        let request = UNNotificationRequest(identifier: "zerobet.morning", content: content, trigger: trigger)
        center.add(request)
    }

    static func silence() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}
