//
//  SleepProvider.swift
//  Rezhimka
//
//  Created by User on 30.08.2025.
//

import Foundation
import Combine

@MainActor
class SleepProvider: ObservableObject {
    @Published var baby: Baby?
    @Published var sleepRecords: [SleepRecord] = []
    @Published var activeSleep: SleepRecord?
    @Published var napReminderEnabled = true
    @Published var nightReminderEnabled = true
    @Published var wearableAlertsEnabled = false
    @Published var bedtime = (hour: 20, minute: 0)
    
    // Добавляем Published свойства для состояния загрузки
    @Published var isLoading = false
    @Published var isSaving = false
    
    private let storageService = StorageService.shared
    private let notificationService = NotificationService.shared
    
    init() {
        Task {
            await loadData()
        }
    }
    
    // MARK: - Computed Properties
    
    // Записи сна за сегодня
    var todaySleepRecords: [SleepRecord] {
        let today = Calendar.current.startOfDay(for: Date())
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today)!
        
        return sleepRecords.filter { record in
            record.startTime >= today && record.startTime < tomorrow
        }.sorted { $0.startTime > $1.startTime }
    }
    
    // Время с последнего пробуждения
    var timeSinceLastWake: TimeInterval? {
        guard let lastWakeTime = lastWakeTime else { return nil }
        return Date().timeIntervalSince(lastWakeTime)
    }
    
    // Последнее время пробуждения
    var lastWakeTime: Date? {
        let completedSleeps = sleepRecords
            .filter { $0.endTime != nil }
            .sorted { $0.endTime! > $1.endTime! }
        
        return completedSleeps.first?.endTime
    }
    
    // Общее время сна за сегодня
    var totalSleepTimeToday: TimeInterval {
        return todaySleepRecords.compactMap { $0.duration }.reduce(0, +)
    }
    
    // Количество дневных снов сегодня
    var napsCountToday: Int {
        return todaySleepRecords.filter { $0.type == .nap }.count
    }
    
    // Средняя длительность дневного сна
    var averageNapDuration: TimeInterval? {
        let napDurations = todaySleepRecords.compactMap { record -> TimeInterval? in
            record.type == .nap ? record.duration : nil
        }
        
        guard !napDurations.isEmpty else { return nil }
        return napDurations.reduce(0, +) / TimeInterval(napDurations.count)
    }
    
    // Рекомендуемое время следующего сна
    var nextRecommendedSleepTime: Date? {
        guard let baby = baby, let lastWake = lastWakeTime else { return nil }
        return lastWake.addingTimeInterval(baby.wakeWindow)
    }
    
    // Время до следующего рекомендуемого сна
    var timeUntilNextSleep: TimeInterval? {
        guard let nextSleep = nextRecommendedSleepTime else { return nil }
        
        let now = Date()
        if nextSleep < now { return 0 }
        return nextSleep.timeIntervalSince(now)
    }
    
    // Проверка, не пора ли спать (прошло больше времени, чем окно бодрствования)
    var isOvertired: Bool {
        guard let baby = baby, let timeSinceWake = timeSinceLastWake else { return false }
        return timeSinceWake > baby.wakeWindow + 900 // +15 минут допуск
    }
    
    // MARK: - Data Loading
    func loadData() async {
        isLoading = true
        
        baby = storageService.loadBaby()
        sleepRecords = storageService.loadSleepRecords()
        activeSleep = sleepRecords.first { $0.isActive }
        
        // Загружаем настройки
        napReminderEnabled = storageService.isNapReminderEnabled()
        nightReminderEnabled = storageService.isNightReminderEnabled()
        wearableAlertsEnabled = storageService.isWearableAlertsEnabled()
        bedtime = storageService.getBedtime()
        
        await checkAndRestoreNotifications()
        
        isLoading = false
    }
    
    // MARK: - Baby Management
    func setBaby(_ baby: Baby) async {
        isSaving = true
        
        // Сначала обновляем UI
        self.baby = baby
        
        // Затем сохраняем в фоне
        await withTaskGroup(of: Void.self) { group in
            group.addTask {
               await self.storageService.saveBaby(baby)
            }
        }
        
        isSaving = false
        print("DEBUG: Baby data updated and saved: \(baby.name)")
    }
    
    func updateBabyName(_ newName: String) async {
        guard let currentBaby = baby else { return }
        
        let updatedBaby = Baby(
            id: currentBaby.id,
            name: newName,
            birthDate: currentBaby.birthDate,
            photoPath: currentBaby.photoPath
        )
        
        await setBaby(updatedBaby)
    }
    
    func updateBabyBirthDate(_ newBirthDate: Date) async {
        guard let currentBaby = baby else { return }
        
        let updatedBaby = Baby(
            id: currentBaby.id,
            name: currentBaby.name,
            birthDate: newBirthDate,
            photoPath: currentBaby.photoPath
        )
        
        await setBaby(updatedBaby)
    }
    
    // MARK: - Sleep Management
    func startSleep(type: SleepType, notes: String? = nil) async {
        guard activeSleep == nil else {
            print("DEBUG: Cannot start sleep - already sleeping")
            return
        }
        
        let sleepRecord = SleepRecord(
            startTime: Date(),
            type: type,
            notes: notes
        )
        
        // Сначала обновляем UI
        sleepRecords.append(sleepRecord)
        activeSleep = sleepRecord
        
        // Затем сохраняем в фоне
        await withTaskGroup(of: Void.self) { group in
            group.addTask {
               await self.storageService.saveSleepRecords(self.sleepRecords)
            }
        }
        
        print("DEBUG: Started \(type) sleep at \(Date())")
        
        // Отменить текущие напоминания, так как малыш уже спит
        if type == .nap {
            await notificationService.cancelNotification(id: 1001)
            print("DEBUG: Cancelled nap reminder - baby is now sleeping")
        }
    }
    
    func endSleep(notes: String? = nil) async {
        guard let currentSleep = activeSleep else {
            print("DEBUG: Cannot end sleep - no active sleep")
            return
        }
        
        let endTime = Date()
        let updatedSleep = currentSleep.copyWith(endTime: endTime, notes: notes)
        
        // Сначала обновляем UI
        if let index = sleepRecords.firstIndex(where: { $0.id == currentSleep.id }) {
            sleepRecords[index] = updatedSleep
        }
        activeSleep = nil
        
        // Затем сохраняем в фоне
        await withTaskGroup(of: Void.self) { group in
            group.addTask {
               await self.storageService.saveSleepRecords(self.sleepRecords)
            }
        }
        
        print("DEBUG: Ended \(currentSleep.type) sleep at \(endTime), duration: \(updatedSleep.duration ?? 0) seconds")
        
        // Запланировать следующее напоминание о дневном сне
        if updatedSleep.type == .nap {
            await scheduleNextNapReminder()
        }
    }
    
    func deleteSleepRecord(_ id: String) async {
        print("DEBUG: Deleting sleep record with id: \(id)")
        
        // Сначала обновляем UI
        sleepRecords.removeAll { $0.id == id }
        if activeSleep?.id == id {
            activeSleep = nil
            print("DEBUG: Deleted active sleep record")
        }
        
        // Затем сохраняем в фоне
        await withTaskGroup(of: Void.self) { group in
            group.addTask {
               await self.storageService.saveSleepRecords(self.sleepRecords)
            }
        }
    }
    
    // MARK: - Settings
    func setNapReminderEnabled(_ enabled: Bool) async {
        // Сначала обновляем UI
        napReminderEnabled = enabled
        
        // Затем сохраняем настройки и обрабатываем уведомления
        await withTaskGroup(of: Void.self) { group in
            group.addTask {
               await self.storageService.setNapReminderEnabled(enabled)
            }
            
            group.addTask {
                if enabled {
                    await self.scheduleNextNapReminder()
                } else {
                    await self.notificationService.cancelNotification(id: 1001)
                }
            }
        }
        
        print("DEBUG: Nap reminder enabled: \(enabled)")
    }
    
    func setNightReminderEnabled(_ enabled: Bool) async {
        // Сначала обновляем UI
        nightReminderEnabled = enabled
        
        // Затем сохраняем настройки и обрабатываем уведомления
        await withTaskGroup(of: Void.self) { group in
            group.addTask {
               await self.storageService.setNightReminderEnabled(enabled)
            }
            
            group.addTask {
                if enabled {
                    await self.scheduleNightReminder()
                } else {
                    await self.notificationService.cancelNotification(id: 1002)
                }
            }
        }
        
        print("DEBUG: Night reminder enabled: \(enabled)")
    }
    
    func setWearableAlertsEnabled(_ enabled: Bool) {
        // Синхронная операция - сразу обновляем UI и сохраняем
        wearableAlertsEnabled = enabled
        storageService.setWearableAlertsEnabled(enabled)
        
        print("DEBUG: Wearable alerts enabled: \(enabled)")
    }
    
    func setBedtime(hour: Int, minute: Int) async {
        // Валидация входных данных
        let validHour = max(0, min(23, hour))
        let validMinute = max(0, min(59, minute))
        
        // Сначала обновляем UI
        bedtime = (hour: validHour, minute: validMinute)
        
        // Затем сохраняем настройки и обрабатываем уведомления
        await withTaskGroup(of: Void.self) { group in
            group.addTask {
               await self.storageService.setBedtime(hour: validHour, minute: validMinute)
            }
            
            group.addTask {
                // Перепланировать ночное напоминание с новым временем
                if await self.nightReminderEnabled {
                    await self.notificationService.cancelNotification(id: 1002)
                    await self.scheduleNightReminder()
                }
            }
        }
        
        print("DEBUG: Bedtime set to \(validHour):\(String(format: "%02d", validMinute))")
    }
    
    // MARK: - Notification Management
    private func checkAndRestoreNotifications() async {
        guard baby != nil else {
            print("DEBUG: Cannot restore notifications - no baby set")
            return
        }
        
        let pendingNotifications = await notificationService.getPendingNotifications()
        let hasNapReminder = pendingNotifications.contains { $0.identifier == "1001" }
        let hasNightReminder = pendingNotifications.contains { $0.identifier == "1002" }
        
        print("DEBUG: Pending notifications - nap: \(hasNapReminder), night: \(hasNightReminder)")
        print("DEBUG: Settings - nap enabled: \(napReminderEnabled), night enabled: \(nightReminderEnabled)")
        print("DEBUG: Current state - active sleep: \(activeSleep?.type.rawValue ?? "none")")
        
        // Используем TaskGroup для параллельного выполнения
        await withTaskGroup(of: Void.self) { group in
            // Дневные напоминания
            if napReminderEnabled {
                if activeSleep == nil && !hasNapReminder {
                    group.addTask {
                        print("DEBUG: Scheduling missing nap reminder")
                        await self.scheduleNextNapReminder()
                    }
                }
                
                if activeSleep != nil && hasNapReminder {
                    group.addTask {
                        print("DEBUG: Cancelling nap reminder - baby is sleeping")
                        await self.notificationService.cancelNotification(id: 1001)
                    }
                }
            }
            
            // Ночные напоминания
            if nightReminderEnabled && !hasNightReminder {
                group.addTask {
                    print("DEBUG: Scheduling missing night reminder")
                    await self.scheduleNightReminder()
                }
            }
        }
    }
    
    private func scheduleNextNapReminder() async {
        guard let baby = baby, napReminderEnabled else {
            print("DEBUG: Cannot schedule nap reminder - baby: \(String(describing: baby)), enabled: \(napReminderEnabled)")
            return
        }
        
        // Если малыш сейчас спит, не планируем напоминание
        guard activeSleep == nil else {
            print("DEBUG: Not scheduling nap reminder - baby is currently sleeping")
            return
        }
        
        guard let nextSleepTime = nextRecommendedSleepTime else {
            print("DEBUG: No next sleep time calculated")
            return
        }
        
        // Напоминание за 15 минут до рекомендуемого времени сна
        let reminderTime = nextSleepTime.addingTimeInterval(-15 * 60)
        
        print("DEBUG: Next sleep time: \(nextSleepTime)")
        print("DEBUG: Reminder time: \(reminderTime)")
        print("DEBUG: Current time: \(Date())")
        
        // Проверяем, что время напоминания еще не прошло
        if reminderTime > Date() {
            print("DEBUG: Scheduling nap reminder for \(baby.name) at \(reminderTime)")
            await notificationService.scheduleSleepReminder(
                id: 1001,
                scheduledTime: reminderTime,
                babyName: baby.name,
                sleepType: "nap"
            )
        } else {
            print("DEBUG: Reminder time has already passed, scheduling immediate reminder")
            // Если время уже прошло, планируем напоминание на ближайшие 5 минут
            let immediateReminderTime = Date().addingTimeInterval(300) // 5 минут
            await notificationService.scheduleSleepReminder(
                id: 1001,
                scheduledTime: immediateReminderTime,
                babyName: baby.name,
                sleepType: "nap"
            )
        }
    }
    
    private func scheduleNightReminder() async {
        guard let baby = baby, nightReminderEnabled else {
            print("DEBUG: Cannot schedule night reminder - baby: \(String(describing: baby)), enabled: \(nightReminderEnabled)")
            return
        }
        
        let now = Date()
        let calendar = Calendar.current
        
        // Используем настраиваемое время отхода ко сну
        var bedtimeToday = calendar.date(bySettingHour: bedtime.hour, minute: bedtime.minute, second: 0, of: now)!
        
        // Напоминание за 30 минут до ночного сна
        let reminderTimeToday = bedtimeToday.addingTimeInterval(-30 * 60)
        
        // Если время напоминания уже прошло сегодня, планируем на завтра
        let targetReminderTime = reminderTimeToday < now ?
            calendar.date(byAdding: .day, value: 1, to: reminderTimeToday)! :
            reminderTimeToday
        
        print("DEBUG: Scheduling night reminder for \(baby.name) at \(targetReminderTime)")
        
        await notificationService.scheduleSleepReminder(
            id: 1002,
            scheduledTime: targetReminderTime,
            babyName: baby.name,
            sleepType: "night"
        )
    }
}
