//
//  StorageService.swift
//  Rezhimka
//
//  Created by User on 30.08.2025.
//


// MARK: - Storage Service

import Foundation

class StorageService {
    static let shared = StorageService()
    private let userDefaults = UserDefaults.standard
    
    private init() {}
    
    // MARK: - Keys
    private enum Keys {
        static let baby = "baby"
        static let sleepRecords = "sleepRecords"
        static let feedingRecords = "feedingRecords"
        static let napReminderEnabled = "napReminderEnabled"
        static let nightReminderEnabled = "nightReminderEnabled"
        static let wearableAlertsEnabled = "wearableAlertsEnabled"
        static let bedtimeHour = "bedtimeHour"
        static let bedtimeMinute = "bedtimeMinute"
    }
    
    // MARK: - Baby Methods
    func saveBaby(_ baby: Baby) {
        if let encoded = try? JSONEncoder().encode(baby) {
            userDefaults.set(encoded, forKey: Keys.baby)
        }
    }
    
    func loadBaby() -> Baby? {
        guard let data = userDefaults.data(forKey: Keys.baby),
              let baby = try? JSONDecoder().decode(Baby.self, from: data) else {
            return nil
        }
        return baby
    }
    
    // MARK: - Sleep Records Methods
    func saveSleepRecords(_ records: [SleepRecord]) {
        if let encoded = try? JSONEncoder().encode(records) {
            userDefaults.set(encoded, forKey: Keys.sleepRecords)
        }
    }
    
    func loadSleepRecords() -> [SleepRecord] {
        guard let data = userDefaults.data(forKey: Keys.sleepRecords),
              let records = try? JSONDecoder().decode([SleepRecord].self, from: data) else {
            return []
        }
        return records
    }
    
    // MARK: - Feeding Records Methods
//    func saveFeedingRecords(_ records: [FeedingRecord]) {
//        if let encoded = try? JSONEncoder().encode(records) {
//            userDefaults.set(encoded, forKey: Keys.feedingRecords)
//        }
//    }
//    
//    func loadFeedingRecords() -> [FeedingRecord] {
//        guard let data = userDefaults.data(forKey: Keys.feedingRecords),
//              let records = try? JSONDecoder().decode([FeedingRecord].self, from: data) else {
//            return []
//        }
//        return records
//    }
    
    // MARK: - Settings Methods
    func setNapReminderEnabled(_ enabled: Bool) {
        userDefaults.set(enabled, forKey: Keys.napReminderEnabled)
    }
    
    func isNapReminderEnabled() -> Bool {
        return userDefaults.object(forKey: Keys.napReminderEnabled) as? Bool ?? true
    }
    
    func setNightReminderEnabled(_ enabled: Bool) {
        userDefaults.set(enabled, forKey: Keys.nightReminderEnabled)
    }
    
    func isNightReminderEnabled() -> Bool {
        return userDefaults.object(forKey: Keys.nightReminderEnabled) as? Bool ?? true
    }
    
    func setWearableAlertsEnabled(_ enabled: Bool) {
        userDefaults.set(enabled, forKey: Keys.wearableAlertsEnabled)
    }
    
    func isWearableAlertsEnabled() -> Bool {
        return userDefaults.object(forKey: Keys.wearableAlertsEnabled) as? Bool ?? false
    }
    
    func setBedtime(hour: Int, minute: Int) {
        userDefaults.set(hour, forKey: Keys.bedtimeHour)
        userDefaults.set(minute, forKey: Keys.bedtimeMinute)
    }
    
    func getBedtime() -> (hour: Int, minute: Int) {
        let hour = userDefaults.object(forKey: Keys.bedtimeHour) as? Int ?? 20
        let minute = userDefaults.object(forKey: Keys.bedtimeMinute) as? Int ?? 0
        return (hour: hour, minute: minute)
    }
}


// MARK: - StorageService Extensions for Feeding

extension StorageService {
    
    // MARK: - Feeding Records
    
    private var feedingRecordsKey: String { "feeding_records" }
    
    func saveFeedingRecords(_ records: [FeedingRecord]) {
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(records)
            UserDefaults.standard.set(data, forKey: feedingRecordsKey)
            print("DEBUG: Saved \(records.count) feeding records")
        } catch {
            print("ERROR: Failed to save feeding records: \(error)")
        }
    }
    
    func loadFeedingRecords() -> [FeedingRecord] {
        guard let data = UserDefaults.standard.data(forKey: feedingRecordsKey) else {
            print("DEBUG: No feeding records found in storage")
            return []
        }
        
        do {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let records = try decoder.decode([FeedingRecord].self, from: data)
            print("DEBUG: Loaded \(records.count) feeding records")
            return records
        } catch {
            print("ERROR: Failed to load feeding records: \(error)")
            return []
        }
    }
    
    // MARK: - Feeding Settings
    
    private var feedingReminderEnabledKey: String { "feeding_reminder_enabled" }
    private var feedingReminderIntervalKey: String { "feeding_reminder_interval" }
    
    func setFeedingReminderEnabled(_ enabled: Bool) {
        UserDefaults.standard.set(enabled, forKey: feedingReminderEnabledKey)
        print("DEBUG: Set feeding reminder enabled: \(enabled)")
    }
    
    func isFeedingReminderEnabled() -> Bool {
        let enabled = UserDefaults.standard.object(forKey: feedingReminderEnabledKey) as? Bool ?? true
        print("DEBUG: Feeding reminder enabled: \(enabled)")
        return enabled
    }
    
    func setFeedingReminderInterval(_ interval: TimeInterval) {
        UserDefaults.standard.set(interval, forKey: feedingReminderIntervalKey)
        print("DEBUG: Set feeding reminder interval: \(interval) seconds (\(interval/3600) hours)")
    }
    
    func getFeedingReminderInterval() -> TimeInterval {
        let interval = UserDefaults.standard.object(forKey: feedingReminderIntervalKey) as? TimeInterval ?? (3 * 3600) // 3 часа по умолчанию
        print("DEBUG: Feeding reminder interval: \(interval) seconds (\(interval/3600) hours)")
        return interval
    }
}
