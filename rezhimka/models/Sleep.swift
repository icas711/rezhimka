//
//  SleepType.swift
//  Rezhimka
//
//  Created by User on 30.08.2025.
//

import Foundation

enum SleepType: String, CaseIterable, Codable {
    case nap = "nap"
    case nightSleep = "night"
    
    var displayName: String {
        switch self {
        case .nap:
            return "Дневной сон"
        case .nightSleep:
            return "Ночной сон"
        }
    }
    
    var icon: String {
        switch self {
        case .nap:
            return "☀️"
        case .nightSleep:
            return "🌙"
        }
    }
}

struct SleepRecord: Identifiable, Codable {
    let id: String
    let startTime: Date
    let endTime: Date?
    let type: SleepType
    let notes: String?
    
    init(id: String = UUID().uuidString,
         startTime: Date,
         endTime: Date? = nil,
         type: SleepType,
         notes: String? = nil) {
        self.id = id
        self.startTime = startTime
        self.endTime = endTime
        self.type = type
        self.notes = notes
    }
    
    // Computed Properties
    
    /// Длительность сна (если сон завершен)
    var duration: TimeInterval? {
        guard let endTime = endTime else { return nil }
        return endTime.timeIntervalSince(startTime)
    }
    
    /// Активный ли сон (не завершен)
    var isActive: Bool {
        return endTime == nil
    }
    
    /// Форматированная длительность
    var formattedDuration: String {
        guard let duration = duration else { return "в процессе" }
        return duration.formattedDuration()
    }
    
    /// Качество сна на основе длительности и типа
    var sleepQuality: SleepQuality {
        guard let duration = duration else { return .unknown }
        
        switch type {
        case .nap:
            if duration < 30 * 60 {        // меньше 30 минут
                return .short
            } else if duration > 3 * 3600 { // больше 3 часов
                return .tooLong
            } else {
                return .good
            }
        case .nightSleep:
            if duration < 6 * 3600 {        // меньше 6 часов
                return .short
            } else if duration > 12 * 3600 { // больше 12 часов
                return .tooLong
            } else {
                return .good
            }
        }
    }
    
    // CopyWith method
    func copyWith(id: String? = nil,
                  startTime: Date? = nil,
                  endTime: Date? = nil,
                  type: SleepType? = nil,
                  notes: String? = nil) -> SleepRecord {
        return SleepRecord(
            id: id ?? self.id,
            startTime: startTime ?? self.startTime,
            endTime: endTime ?? self.endTime,
            type: type ?? self.type,
            notes: notes ?? self.notes
        )
    }
}

enum SleepQuality: String, CaseIterable {
    case short = "short"
    case good = "good"
    case tooLong = "tooLong"
    case unknown = "unknown"
    
    var displayName: String {
        switch self {
        case .short:
            return "Короткий"
        case .good:
            return "Хороший"
        case .tooLong:
            return "Слишком долгий"
        case .unknown:
            return "Неизвестно"
        }
    }
    
    var color: String {
        switch self {
        case .short:
            return "orange"
        case .good:
            return "green"
        case .tooLong:
            return "red"
        case .unknown:
            return "gray"
        }
    }
    
    var icon: String {
        switch self {
        case .short:
            return "⚠️"
        case .good:
            return "✅"
        case .tooLong:
            return "❌"
        case .unknown:
            return "❓"
        }
    }
}
