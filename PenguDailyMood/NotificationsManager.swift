import UserNotifications
import SwiftUI

class NotificationsManager: ObservableObject {
    @Published var permissionGranted: Bool = false
    @AppStorage("notificationsEnabled") var notificationsEnabled: Bool = false {
        didSet { notificationsEnabled ? scheduleReminder() : cancelAll() }
    }
    @AppStorage("reminderHour") var reminderHour: Int = 21
    @AppStorage("reminderMinute") var reminderMinute: Int = 0
    
    init() {
        checkPermission()
    }
    
    func checkPermission() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.permissionGranted = settings.authorizationStatus == .authorized
            }
        }
    }
    
    func requestPermission(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, _ in
            DispatchQueue.main.async {
                self.permissionGranted = granted
                completion(granted)
            }
        }
    }
    
    func scheduleReminder() {
        cancelAll()
        guard notificationsEnabled else { return }
        let content = UNMutableNotificationContent()
        content.title = "🐧 Time to log your day!"
        content.body = "How's your energy today? Pengu is waiting for you."
        content.sound = .default
        
        var components = DateComponents()
        components.hour = reminderHour
        components.minute = reminderMinute
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(identifier: "daily_reminder", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }
    
    func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
    
    func updateReminderTime(hour: Int, minute: Int) {
        reminderHour = hour
        reminderMinute = minute
        if notificationsEnabled { scheduleReminder() }
    }
    
    var reminderTimeString: String {
        let h = reminderHour
        let m = reminderMinute
        let period = h >= 12 ? "PM" : "AM"
        let displayH = h > 12 ? h - 12 : (h == 0 ? 12 : h)
        return String(format: "%d:%02d %@", displayH, m, period)
    }
}
