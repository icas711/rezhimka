import Foundation
import UserNotifications

class NotificationService: NSObject, ObservableObject {
    static let shared = NotificationService()
    
    private let notificationCenter = UNUserNotificationCenter.current()
    
    override init() {
        super.init()
        notificationCenter.delegate = self
        setupNotificationCategories()
    }
    
    // MARK: - Permission Management
    
    func requestPermission() async -> Bool {
        do {
            let granted = try await notificationCenter.requestAuthorization(options: [.alert, .sound, .badge])
            print("DEBUG: Notification permission granted: \(granted)")
            return granted
        } catch {
            print("ERROR: Failed to request notification permission: \(error)")
            return false
        }
    }
    
    func checkPermissionStatus() async -> UNAuthorizationStatus {
        let settings = await notificationCenter.notificationSettings()
        return settings.authorizationStatus
    }
    
    // MARK: - Notification Categories Setup
    
    private func setupNotificationCategories() {
        // Действия для напоминаний о сне
        let startSleepAction = UNNotificationAction(
            identifier: "START_SLEEP",
            title: "Начать сон",
            options: []
        )
        
        let snoozeAction = UNNotificationAction(
            identifier: "SNOOZE",
            title: "Отложить на 15 мин",
            options: []
        )
        
        let sleepCategory = UNNotificationCategory(
            identifier: "SLEEP_REMINDER",
            actions: [startSleepAction, snoozeAction],
            intentIdentifiers: [],
            options: []
        )
        
        // Действия для напоминаний о кормлении
        let startFeedingAction = UNNotificationAction(
            identifier: "START_FEEDING",
            title: "Начать кормление",
            options: []
        )
        
        let feedingCategory = UNNotificationCategory(
            identifier: "FEEDING_REMINDER",
            actions: [startFeedingAction, snoozeAction],
            intentIdentifiers: [],
            options: []
        )
        
        notificationCenter.setNotificationCategories([sleepCategory, feedingCategory])
    }
    
    // MARK: - Sleep Notifications
    
    func scheduleSleepReminder(id: Int, scheduledTime: Date, babyName: String, sleepType: String) async {
        let content = UNMutableNotificationContent()
        
        switch sleepType {
        case "nap":
            content.title = "Время дневного сна"
            content.body = "Пора укладывать \(babyName) спать ☀️😴"
        case "night":
            content.title = "Время готовиться ко сну"
            content.body = "Скоро пора укладывать \(babyName) на ночь 🌙✨"
        default:
            content.title = "Время сна"
            content.body = "Пора укладывать \(babyName) спать 😴"
        }
        
        content.sound = .default
        content.categoryIdentifier = "SLEEP_REMINDER"
        content.userInfo = [
            "type": "sleep_reminder",
            "sleep_type": sleepType,
            "baby_name": babyName
        ]
        
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: scheduledTime)
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: String(id), content: content, trigger: trigger)
        
        do {
            try await notificationCenter.add(request)
            print("DEBUG: Scheduled \(sleepType) sleep reminder for \(scheduledTime)")
        } catch {
            print("ERROR: Failed to schedule sleep reminder: \(error)")
        }
    }
    
    // MARK: - Feeding Notifications
    
    func scheduleFeedingReminder(id: Int, scheduledTime: Date, babyName: String) async {
        let content = UNMutableNotificationContent()
        content.title = "Время кормления"
        content.body = "Пора покормить \(babyName) 🍼"
        content.sound = .default
        content.categoryIdentifier = "FEEDING_REMINDER"
        
        content.userInfo = [
            "type": "feeding_reminder",
            "baby_name": babyName
        ]
        
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: scheduledTime)
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: String(id), content: content, trigger: trigger)
        
        do {
            try await notificationCenter.add(request)
            print("DEBUG: Scheduled feeding reminder for \(scheduledTime)")
        } catch {
            print("ERROR: Failed to schedule feeding reminder: \(error)")
        }
    }
    
    // MARK: - General Notification Management
    
    func cancelNotification(id: Int) async {
        notificationCenter.removePendingNotificationRequests(withIdentifiers: [String(id)])
        print("DEBUG: Cancelled notification with id: \(id)")
    }
    
    func cancelAllNotifications() async {
        notificationCenter.removeAllPendingNotificationRequests()
        print("DEBUG: Cancelled all pending notifications")
    }
    
    func getPendingNotifications() async -> [UNNotificationRequest] {
        let requests = await notificationCenter.pendingNotificationRequests()
        print("DEBUG: Found \(requests.count) pending notifications")
        return requests
    }
    
    func getDeliveredNotifications() async -> [UNNotification] {
        let notifications = await notificationCenter.deliveredNotifications()
        print("DEBUG: Found \(notifications.count) delivered notifications")
        return notifications
    }
    
    // MARK: - Snooze Functionality
    
    func snoozeNotification(originalId: Int, babyName: String, type: String, minutes: Int = 15) async {
        // Отменяем оригинальное уведомление
        await cancelNotification(id: originalId)
        
        // Создаем новое уведомление через указанное количество минут
        let snoozeTime = Date().addingTimeInterval(TimeInterval(minutes * 60))
        
        switch type {
        case "sleep_reminder":
            await scheduleSleepReminder(id: originalId, scheduledTime: snoozeTime, babyName: babyName, sleepType: "nap")
        case "feeding_reminder":
            await scheduleFeedingReminder(id: originalId, scheduledTime: snoozeTime, babyName: babyName)
        default:
            print("DEBUG: Unknown notification type for snooze: \(type)")
        }
    }
}

// MARK: - UNUserNotificationCenterDelegate

extension NotificationService: UNUserNotificationCenterDelegate {
    
    // Обработка уведомлений когда приложение на переднем плане
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        print("DEBUG: Will present notification: \(notification.request.identifier)")
        if #available(iOS 14.0, *) {
            completionHandler([.banner, .list, .sound, .badge])
        } else {
            completionHandler([.alert, .sound, .badge])
        }
    }
    
    // Обработка действий пользователя с уведомлениями
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        print("DEBUG: Received notification response: \(response.actionIdentifier)")
        
        let userInfo = response.notification.request.content.userInfo
        let babyName = userInfo["baby_name"] as? String ?? "малыша"
        let type = userInfo["type"] as? String ?? ""
        
        Task {
            await handleNotificationAction(
                actionIdentifier: response.actionIdentifier,
                notificationId: Int(response.notification.request.identifier) ?? 0,
                babyName: babyName,
                type: type
            )
        }
        
        completionHandler()
    }
    
    // MARK: - Action Handlers
    
    private func handleNotificationAction(actionIdentifier: String, notificationId: Int, babyName: String, type: String) async {
        switch actionIdentifier {
        case "START_SLEEP":
            print("DEBUG: User chose to start sleep for \(babyName)")
            // Здесь можно добавить логику для автоматического начала сна
            // Например, через NotificationCenter или делегат
            NotificationCenter.default.post(name: .startSleepFromNotification, object: nil)
            
        case "START_FEEDING":
            print("DEBUG: User chose to start feeding for \(babyName)")
            // Здесь можно добавить логику для автоматического начала кормления
            NotificationCenter.default.post(name: .startFeedingFromNotification, object: nil)
            
        case "SNOOZE":
            print("DEBUG: User chose to snooze notification")
            await snoozeNotification(originalId: notificationId, babyName: babyName, type: type)
            
        case UNNotificationDefaultActionIdentifier:
            print("DEBUG: User tapped notification")
            // Открыть приложение на соответствующем экране
            
        default:
            print("DEBUG: Unknown action identifier: \(actionIdentifier)")
        }
    }
}

// MARK: - Notification Names

extension Notification.Name {
    static let startSleepFromNotification = Notification.Name("startSleepFromNotification")
    static let startFeedingFromNotification = Notification.Name("startFeedingFromNotification")
}

// MARK: - Helper Extensions

extension NotificationService {
    
    /// Проверяет, есть ли активные уведомления определенного типа
    func hasActiveSleepReminder() async -> Bool {
        let pending = await getPendingNotifications()
        return pending.contains { $0.identifier == "1001" || $0.identifier == "1002" }
    }
    
    func hasActiveFeedingReminder() async -> Bool {
        let pending = await getPendingNotifications()
        return pending.contains { $0.identifier == "2001" }
    }
    
    /// Получает информацию о следующем запланированном уведомлении
    func getNextScheduledNotification() async -> (type: String, time: Date)? {
        let pending = await getPendingNotifications()
        
        var earliestNotification: UNNotificationRequest?
        var earliestTime: Date?
        
        for request in pending {
            if let trigger = request.trigger as? UNCalendarNotificationTrigger,
               let nextTriggerDate = trigger.nextTriggerDate() {
                if earliestTime == nil || nextTriggerDate < earliestTime! {
                    earliestTime = nextTriggerDate
                    earliestNotification = request
                }
            }
        }
        
        guard let notification = earliestNotification,
              let time = earliestTime,
              let type = notification.content.userInfo["type"] as? String else {
            return nil
        }
        
        return (type: type, time: time)
    }
}
