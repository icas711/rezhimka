//
//  time.swift
//  Rezhimka
//
//  Created by User on 31.08.2025.
//

import Foundation

// MARK: - Helper Extensions
extension TimeInterval {
    var formatted: String {
        let hours = Int(self) / 3600
        let minutes = (Int(self) % 3600) / 60
        
        if hours > 0 {
            return "\(hours)ч \(minutes)м"
        } else {
            return "\(minutes)м"
        }
    }
}
