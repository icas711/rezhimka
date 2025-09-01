//
//  SoundCategory.swift
//  Rezhimka
//
//  Created by User on 31.08.2025.
//

import AVFoundation

enum SoundCategory: String, CaseIterable {
    case lullabies = "Колыбельные"
    case whiteNoise = "Белый шум"
    case nature = "Природа"
    case household = "Домашние звуки"
    case transport = "Транспорт"
    case shushing = "Успокаивающие"
}

// MARK: - Звуковая запись
struct SoundItem: Identifiable {
    let id: String
    let name: String
    let filename: String
    let category: SoundCategory
    let displayName: String
    
    var fileURL: URL? {
        Bundle.main.url(forResource: filename, withExtension: nil)
    }
}

// MARK: - Библиотека звуков
struct SoundLibrary {
    static let sounds: [SoundItem] = [
        SoundItem(id: "white_noise", name: "white_noise", filename: "white_noise.m4a", category: .whiteNoise, displayName: "Белый шум"),
        SoundItem(id: "pink_noise", name: "pink_noise", filename: "pink_noise.m4a", category: .whiteNoise, displayName: "Розовый шум"),
        SoundItem(id: "brown_noise", name: "brown_noise", filename: "brown_noise.m4a", category: .whiteNoise, displayName: "Коричневый шум"),
        SoundItem(id: "lullabie1", name: "lullabie1", filename: "lullabie1.m4a", category: .lullabies, displayName: "Колыбельная 1"),
        SoundItem(id: "lullabie2", name: "lullabie2", filename: "lullabie2.m4a", category: .lullabies, displayName: "Колыбельная 2"),
        SoundItem(id: "lullabie3", name: "lullabie3", filename: "lullabie3.m4a", category: .lullabies, displayName: "Колыбельная 3"),
        SoundItem(id: "lullabie4", name: "lullabie4", filename: "lullabie4.m4a", category: .lullabies, displayName: "Колыбельная 4"),
        SoundItem(id: "lullabie5", name: "lullabie5", filename: "lullabie5.m4a", category: .lullabies, displayName: "Колыбельная 5"),
        SoundItem(id: "lullabie6", name: "lullabie6", filename: "lullabie6.m4a", category: .lullabies, displayName: "Колыбельная 6"),
        // Добавь остальные звуки по аналогии
    ]
    
    static func sounds(for category: SoundCategory) -> [SoundItem] {
        sounds.filter { $0.category == category }
    }
}
