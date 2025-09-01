//
//  FeedingProvider.swift
//  Rezhimka
//
//  Created by User on 30.08.2025.
//


import Foundation
import Combine

@MainActor
class FeedingProvider: ObservableObject {
    @Published var baby: Baby?
    @Published var feedingRecords: [FeedingRecord] = []
    @Published var activeFeeding: FeedingRecord?
    @Published var feedingReminderEnabled = true
    @Published var reminderInterval: TimeInterval = 3 * 3600 // 3 часа в секундах
    
    private let storageService = StorageService.shared
    private let notificationService = NotificationService.shared
    
    init() {
        Task {
            await loadData()
        }
    }
    
    // MARK: - Computed Properties
    
    // Записи кормления за сегодня
    var todayFeedingRecords: [FeedingRecord] {
        let today = Calendar.current.startOfDay(for: Date())
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today)!
        
        return feedingRecords.filter { record in
            record.startTime >= today && record.startTime < tomorrow
        }.sorted { $0.startTime > $1.startTime }
    }
    
    // Время с последнего кормления
    var timeSinceLastFeeding: TimeInterval? {
        let completedFeedings = feedingRecords
            .filter { $0.endTime != nil || $0.type == .bottle }
            .sorted {
                let endTime1 = $0.endTime ?? $0.startTime
                let endTime2 = $1.endTime ?? $1.startTime
                return endTime1 > endTime2
            }
        
        guard let lastFeeding = completedFeedings.first else { return nil }
        let lastFeedingTime = lastFeeding.endTime ?? lastFeeding.startTime
        return Date().timeIntervalSince(lastFeedingTime)
    }
    
    // Время последнего кормления
    var lastFeedingTime: Date? {
        let completedFeedings = feedingRecords
            .filter { $0.endTime != nil || $0.type == .bottle }
            .sorted {
                let endTime1 = $0.endTime ?? $0.startTime
                let endTime2 = $1.endTime ?? $1.startTime
                return endTime1 > endTime2
            }
        
        return completedFeedings.first?.endTime ?? completedFeedings.first?.startTime
    }
    
    // Рекомендуемое время следующего кормления
    var nextRecommendedFeedingTime: Date? {
        guard let lastFeedingTime = lastFeedingTime else { return nil }
        return lastFeedingTime.addingTimeInterval(reminderInterval)
    }
    
    // Время до следующего кормления
    var timeUntilNextFeeding: TimeInterval? {
        guard let nextFeeding = nextRecommendedFeedingTime else { return nil }
        
        let now = Date()
        if nextFeeding < now { return 0 }
        return nextFeeding.timeIntervalSince(now)
    }
    
    // MARK: - Data Loading
    func loadData() async {
        baby = storageService.loadBaby()
        feedingRecords = storageService.loadFeedingRecords()
        activeFeeding = feedingRecords.first { $0.isActive }
        
        // Загружаем настройки
        feedingReminderEnabled = storageService.isFeedingReminderEnabled()
        reminderInterval = storageService.getFeedingReminderInterval()
        
        await checkAndRestoreNotifications()
    }
    
    // MARK: - Baby Management
    func setBaby(_ baby: Baby) {
        self.baby = baby
        storageService.saveBaby(baby)
    }
    
    // MARK: - Feeding Management
    func startFeeding(_ type: FeedingType, breastSide: String? = nil) async {
        guard activeFeeding == nil else { return } // Уже кормим
        
        let feedingRecord = FeedingRecord(
            startTime: Date(),
            type: type,
            breastSide: breastSide
        )
        
        feedingRecords.append(feedingRecord)
        activeFeeding = feedingRecord
        storageService.saveFeedingRecords(feedingRecords)
        
        // Отменить напоминания, так как кормление началось
        await notificationService.cancelNotification(id: 2001)
    }
    
    func endFeeding() async {
        guard let currentFeeding = activeFeeding else { return }
        
        let updatedFeeding = currentFeeding.copyWith(endTime: Date())
        
        if let index = feedingRecords.firstIndex(where: { $0.id == currentFeeding.id }) {
            feedingRecords[index] = updatedFeeding
        }
        
        activeFeeding = nil
        storageService.saveFeedingRecords(feedingRecords)
        
        // Запланировать следующее напоминание о кормлении
        await scheduleNextFeedingReminder()
    }
    
    func addBottleFeeding(_ amountMl: Int, notes: String? = nil) async {
        let feedingRecord = FeedingRecord(
            startTime: Date(),
            endTime: Date(),
            type: .bottle,
            amountMl: amountMl,
            notes: notes
        )
        
        feedingRecords.append(feedingRecord)
        storageService.saveFeedingRecords(feedingRecords)
        
        // Запланировать следующее напоминание о кормлении
        await scheduleNextFeedingReminder()
    }
    
    func addSolidFoodFeeding(notes: String? = nil) async {
        let feedingRecord = FeedingRecord(
            startTime: Date(),
            endTime: Date(),
            type: .solidFood,
            notes: notes
        )
        
        feedingRecords.append(feedingRecord)
        storageService.saveFeedingRecords(feedingRecords)
        
        // Запланировать следующее напоминание о кормлении
        await scheduleNextFeedingReminder()
    }
    
    func deleteFeedingRecord(_ id: String) {
        feedingRecords.removeAll { $0.id == id }
        if activeFeeding?.id == id {
            activeFeeding = nil
        }
        storageService.saveFeedingRecords(feedingRecords)
    }
    
    // MARK: - Settings
    func setFeedingReminderEnabled(_ enabled: Bool) async {
        feedingReminderEnabled = enabled
        storageService.setFeedingReminderEnabled(enabled)
        
        if enabled {
            await scheduleNextFeedingReminder()
        } else {
            await notificationService.cancelNotification(id: 2001)
        }
    }
    
    func setReminderInterval(_ interval: TimeInterval) async {
        reminderInterval = interval
        storageService.setFeedingReminderInterval(interval)
        
        // Перепланировать напоминание с новым интервалом
        if feedingReminderEnabled {
            await notificationService.cancelNotification(id: 2001)
            await scheduleNextFeedingReminder()
        }
    }
    
    // MARK: - Notification Management
    private func checkAndRestoreNotifications() async {
        guard baby != nil else { return }
        
        let pendingNotifications = await notificationService.getPendingNotifications()
        let hasFeedingReminder = pendingNotifications.contains { $0.identifier == "2001" }
        
        // Напоминания о кормлении
        if feedingReminderEnabled {
            if activeFeeding == nil && !hasFeedingReminder {
                await scheduleNextFeedingReminder()
            }
            
            if activeFeeding != nil && hasFeedingReminder {
                await notificationService.cancelNotification(id: 2001)
            }
        }
    }
    
    private func scheduleNextFeedingReminder() async {
        // guard let baby = baby, feedingReminderEnabled else {
        //     print("DEBUG: Cannot schedule feeding reminder - baby: \(String(describing: baby)), enabled: \(feedingReminderEnabled)")
        //     return
        // }
        
        // guard let nextFeedingTime = nextRecommendedFeedingTime else {
        //     print("DEBUG: No next feeding time calculated")
        //     return
        // }
        
        // // Напоминание за 15 минут до рекомендуемого времени кормления
        // let reminderTime = nextFeedingTime.addingTimeInterval(-15 * 60)
        
        // print("DEBUG: Next feeding time: \(nextFeedingTime)")
        // print("DEBUG: Reminder time: \(reminderTime)")
        // print("DEBUG: Current time: \(Date())")
        
        // // Проверяем, что время напоминания еще не прошло
        // if reminderTime > Date() {
        //     print("DEBUG: Scheduling feeding reminder for \(baby.name) at \(reminderTime)")
        //     await notificationService.scheduleFeedingReminder(
        //         id: 2001,
        //         scheduledTime: reminderTime,
        //         babyName: baby.name
        //     )
        // } else {
        //     print("DEBUG: Reminder time has already passed")
        // }
    }
}
