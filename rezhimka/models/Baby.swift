//
//  Baby.swift
//  Rezhimka
//
//  Created by User on 30.08.2025.
//

import Foundation

struct Baby: Identifiable, Codable {
    let id: String
    let name: String
    let birthDate: Date
    let photoPath: String?
    
    init(id: String = UUID().uuidString,
         name: String,
         birthDate: Date,
         photoPath: String? = nil) {
        self.id = id
        self.name = name
        self.birthDate = birthDate
        self.photoPath = photoPath
    }
    
    // Computed Properties
    
    /// Возраст ребенка в днях
    var ageInDays: Int {
        Calendar.current.dateComponents([.day], from: birthDate, to: Date()).day ?? 0
    }
    
    /// Возраст ребенка в неделях
    var ageInWeeks: Int {
        ageInDays / 7
    }
    
    /// Возраст ребенка в месяцах
    var ageInMonths: Int {
        Calendar.current.dateComponents([.month], from: birthDate, to: Date()).month ?? 0
    }
    
    /// Рекомендуемое окно бодрствования в зависимости от возраста
    var wakeWindow: TimeInterval {
        switch ageInWeeks {
        case 0..<2:   // 0-2 недели
            return 45 * 60        // 45 минут
        case 2..<6:   // 2-6 недель
            return 60 * 60        // 1 час
        case 6..<12:  // 6-12 недель (1.5-3 месяца)
            return 75 * 60        // 1 час 15 минут
        case 12..<20: // 3-5 месяцев
            return 90 * 60        // 1.5 часа
        case 20..<32: // 5-8 месяцев
            return 2.5 * 3600     // 2.5 часа
        case 32..<52: // 8-12 месяцев
            return 3 * 3600       // 3 часа
        case 52..<104: // 1-2 года
            return 4 * 3600       // 4 часа
        default:      // 2+ года
            return 5 * 3600       // 5 часов
        }
    }
    
    /// Рекомендуемое количество дневных снов
    var recommendedNapsCount: Int {
        switch ageInMonths {
        case 0..<3:   return 4-5  // 4-5 снов
        case 3..<6:   return 3-4  // 3-4 сна
        case 6..<9:   return 2-3  // 2-3 сна
        case 9..<15:  return 2    // 2 сна
        case 15..<36: return 1    // 1 сон
        default:      return 0    // без дневного сна
        }
    }
    
    /// Рекомендуемое общее время сна в сутки
    var recommendedTotalSleepTime: TimeInterval {
        switch ageInMonths {
        case 0..<1:   return 14.5 * 3600  // 14-17 часов
        case 1..<4:   return 13.5 * 3600  // 12-15 часов
        case 4..<12:  return 12.5 * 3600  // 11-14 часов
        case 12..<24: return 12 * 3600    // 11-13 часов
        case 24..<36: return 11.5 * 3600  // 10-13 часов
        default:      return 11 * 3600    // 10-12 часов
        }
    }
    
    /// Форматированный возраст для отображения
    var formattedAge: String {
        let years = ageInDays / 365
        let months = (ageInDays % 365) / 30
        let days = ageInDays % 30
        
        if years > 0 {
            return months > 0 ? "\(years)г \(months)м" : "\(years)г"
        } else if months > 0 {
            return days > 0 ? "\(months)м \(days)д" : "\(months)м"
        } else {
            return "\(days)д"
        }
    }
    
    static func == (lhs: Baby, rhs: Baby) -> Bool {
          return lhs.id == rhs.id &&
                 lhs.name == rhs.name &&
                 lhs.birthDate == rhs.birthDate &&
                 lhs.photoPath == rhs.photoPath
      }
      
      func hash(into hasher: inout Hasher) {
          hasher.combine(id)
          hasher.combine(name)
          hasher.combine(birthDate)
          hasher.combine(photoPath)
      }
}
