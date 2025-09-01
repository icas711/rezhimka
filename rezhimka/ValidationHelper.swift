//
//  ValidationHelper.swift
//  Rezhimka
//
//  Created by User on 30.08.2025.
//


// MARK: - Utils and Extensions

import SwiftUI
import Foundation

// MARK: - Color Extensions
extension Color {
    // Индиго цвета для соответствия Flutter дизайну
    static let primaryIndigo = Color(red: 0.26, green: 0.37, blue: 0.77) // Colors.indigo
    static let lightIndigo = Color(red: 0.96, green: 0.97, blue: 1.0) // Colors.indigo[50]
    static let cardBackground = Color.white
    static let shadowColor = Color.black.opacity(0.1)
}

// MARK: - Date Extensions
extension Date {
    /// Форматирует дату для отображения времени (HH:mm)
        func formattedTime() -> String {
            let formatter = DateFormatter()
            formatter.timeStyle = .short
            formatter.locale = Locale(identifier: "ru_RU")
            return formatter.string(from: self)
        }
        
        /// Форматирует дату для отображения даты и времени
        func formattedDateTime() -> String {
            let formatter = DateFormatter()
            formatter.dateStyle = .short
            formatter.timeStyle = .short
            formatter.locale = Locale(identifier: "ru_RU")
            return formatter.string(from: self)
        }
        
        /// Проверяет, является ли дата сегодняшней
        var isToday: Bool {
            Calendar.current.isDateInToday(self)
        }
        
        /// Проверяет, является ли дата вчерашней
        var isYesterday: Bool {
            Calendar.current.isDateInYesterday(self)
        }
    
    /// Получает начало дня для даты
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }
    
    /// Получает конец дня для даты
    var endOfDay: Date {
        var components = DateComponents()
        components.day = 1
        components.second = -1
        return Calendar.current.date(byAdding: components, to: startOfDay) ?? self
    }
    
    /// Форматирует время как HH:mm
    var timeString: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: self)
    }
    
    /// Форматирует дату
    var dateString: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: self)
    }
    
    /// Форматирует дату и время
    var dateTimeString: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: self)
    }
}

// MARK: - TimeInterval Extensions
extension TimeInterval {
    /// Форматирует продолжительность в читаемый вид
    var durationString: String {
        let hours = Int(self) / 3600
        let minutes = (Int(self) % 3600) / 60
        
        if hours > 0 {
            return "\(hours)ч \(minutes)м"
        } else {
            return "\(minutes)м"
        }
    }
    
    /// Проверяет, является ли интервал отрицательным или нулевым
    var isOverdue: Bool {
        return self <= 0
    }
    /// Форматирует TimeInterval в удобочитаемую строку (например, "2ч 30м")
        func formattedDuration() -> String {
            let totalMinutes = Int(self / 60)
            let hours = totalMinutes / 60
            let minutes = totalMinutes % 60
            
            if hours > 0 {
                return "\(hours)ч \(minutes)м"
            } else {
                return "\(minutes)м"
            }
        }
        
        /// Форматирует TimeInterval в строку для отображения времени до события
        func formattedTimeUntil() -> String {
            if self <= 0 {
                return "Сейчас"
            }
            
            let totalMinutes = Int(self / 60)
            let hours = totalMinutes / 60
            let minutes = totalMinutes % 60
            
            if hours > 0 {
                return "через \(hours)ч \(minutes)м"
            } else if minutes > 0 {
                return "через \(minutes)м"
            } else {
                return "менее минуты"
            }
        }
}

// MARK: - View Extensions
extension View {
    /// Применяет стиль карточки
    func cardStyle(padding: CGFloat = 16) -> some View {
        self
            .padding(padding)
            .background(Color.cardBackground)
            .cornerRadius(12)
            .shadow(color: Color.shadowColor, radius: 4, x: 0, y: 2)
    }
    
    /// Применяет стиль кнопки
    func buttonStyle(backgroundColor: Color, foregroundColor: Color = .white, isDisabled: Bool = false) -> some View {
        self
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(isDisabled ? Color.gray : backgroundColor)
            .foregroundColor(foregroundColor)
            .cornerRadius(8)
            .disabled(isDisabled)
    }
}

// MARK: - String Extensions
extension String {
    /// Проверяет, является ли строка пустой или содержит только пробелы
    var isBlank: Bool {
        return trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    /// Обрезает строку до указанной длины
    func truncated(to length: Int) -> String {
        if self.count <= length {
            return self
        }
        return String(self.prefix(length)) + "..."
    }
}

// MARK: - Notification Extensions
extension UNUserNotificationCenter {
    /// Проверяет статус разрешений на уведомления
    func checkAuthorizationStatus() async -> UNAuthorizationStatus {
        let settings = await notificationSettings()
        return settings.authorizationStatus
    }
}

// MARK: - Calendar Extensions
extension Calendar {
    /// Получает количество дней между двумя датами
    func numberOfDays(from fromDate: Date, to toDate: Date) -> Int {
        let components = dateComponents([.day], from: fromDate, to: toDate)
        return components.day ?? 0
    }
    
    /// Получает количество недель между двумя датами
    func numberOfWeeks(from fromDate: Date, to toDate: Date) -> Int {
        return numberOfDays(from: fromDate, to: toDate) / 7
    }
    
    /// Получает количество месяцев между двумя датами
    func numberOfMonths(from fromDate: Date, to toDate: Date) -> Int {
        let components = dateComponents([.month], from: fromDate, to: toDate)
        return components.month ?? 0
    }
}

// MARK: - Validation Helpers
struct ValidationHelper {
    /// Валидирует имя малыша
    static func validateBabyName(_ name: String) -> Bool {
        return !name.isBlank && name.count >= 2 && name.count <= 50
    }
    
    /// Валидирует дату рождения
    static func validateBirthDate(_ date: Date) -> Bool {
        let now = Date()
        let maxAge = Calendar.current.date(byAdding: .year, value: -5, to: now) ?? now
        return date <= now && date >= maxAge
    }
}

// MARK: - Error Types
enum AppError: LocalizedError {
    case invalidBabyData
    case savingFailed
    case loadingFailed
    case notificationPermissionDenied
    
    var errorDescription: String? {
        switch self {
        case .invalidBabyData:
            return "Неверные данные о малыше"
        case .savingFailed:
            return "Ошибка сохранения данных"
        case .loadingFailed:
            return "Ошибка загрузки данных"
        case .notificationPermissionDenied:
            return "Разрешение на уведомления не предоставлено"
        }
    }
}

// MARK: - Constants
struct AppConstants {
    struct NotificationIDs {
        static let napReminder = 1001
        static let nightReminder = 1002
    }
    
    struct Timing {
        static let napReminderAdvance: TimeInterval = 15 * 60 // 15 минут
        static let nightReminderAdvance: TimeInterval = 30 * 60 // 30 минут
    }
    
    struct Limits {
        static let maxBabyNameLength = 50
        static let minBabyNameLength = 2
    }
}

// MARK: - Debug Helper
struct DebugHelper {
    static func log(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        #if DEBUG
        let fileName = (file as NSString).lastPathComponent
        print("[\(fileName):\(line)] \(function): \(message)")
        #endif
    }
}
