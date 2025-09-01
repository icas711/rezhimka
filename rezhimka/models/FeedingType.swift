//
//  FeedingType.swift
//  Rezhimka
//
//  Created by User on 30.08.2025.
//


import Foundation

// MARK: - FeedingType Enum
enum FeedingType: String, CaseIterable, Codable {
    case breastfeeding = "breastfeeding"
    case bottle = "bottle"
    case solidFood = "solidFood"
    
    var displayName: String {
        switch self {
        case .breastfeeding:
            return "Грудное вскармливание"
        case .bottle:
            return "Бутылочка"
        case .solidFood:
            return "Твердая пища"
        }
    }
}

struct FeedingRecord: Identifiable, Codable {
    let id: String
    let startTime: Date
    let endTime: Date?
    let type: FeedingType
    let amountMl: Int? // для бутылочки
    let breastSide: String? // L, R, или Both для грудного вскармливания
    let notes: String?
    
    init(id: String = UUID().uuidString,
         startTime: Date,
         endTime: Date? = nil,
         type: FeedingType,
         amountMl: Int? = nil,
         breastSide: String? = nil,
         notes: String? = nil) {
        self.id = id
        self.startTime = startTime
        self.endTime = endTime
        self.type = type
        self.amountMl = amountMl
        self.breastSide = breastSide
        self.notes = notes
    }
    
    // Computed Properties
    var duration: TimeInterval? {
        guard let endTime = endTime else { return nil }
        return endTime.timeIntervalSince(startTime)
    }
    
    var isActive: Bool {
        return endTime == nil && type != .bottle
    }
    
    // CopyWith method
    func copyWith(id: String? = nil,
                  startTime: Date? = nil,
                  endTime: Date? = nil,
                  type: FeedingType? = nil,
                  amountMl: Int? = nil,
                  breastSide: String? = nil,
                  notes: String? = nil) -> FeedingRecord {
        return FeedingRecord(
            id: id ?? self.id,
            startTime: startTime ?? self.startTime,
            endTime: endTime ?? self.endTime,
            type: type ?? self.type,
            amountMl: amountMl ?? self.amountMl,
            breastSide: breastSide ?? self.breastSide,
            notes: notes ?? self.notes
        )
    }
}

// MARK: - JSON Support
extension FeedingRecord {
    enum CodingKeys: String, CodingKey {
        case id, startTime, endTime, type, amountMl, breastSide, notes
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        id = try container.decode(String.self, forKey: .id)
        startTime = try container.decode(Date.self, forKey: .startTime)
        endTime = try container.decodeIfPresent(Date.self, forKey: .endTime)
        type = try container.decode(FeedingType.self, forKey: .type)
        amountMl = try container.decodeIfPresent(Int.self, forKey: .amountMl)
        breastSide = try container.decodeIfPresent(String.self, forKey: .breastSide)
        notes = try container.decodeIfPresent(String.self, forKey: .notes)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(id, forKey: .id)
        try container.encode(startTime, forKey: .startTime)
        try container.encodeIfPresent(endTime, forKey: .endTime)
        try container.encode(type, forKey: .type)
        try container.encodeIfPresent(amountMl, forKey: .amountMl)
        try container.encodeIfPresent(breastSide, forKey: .breastSide)
        try container.encodeIfPresent(notes, forKey: .notes)
    }
}
