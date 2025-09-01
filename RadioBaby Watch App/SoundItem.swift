//
//  SoundItem.swift
//  Rezhimka
//
//  Created by User on 31.08.2025.
//


import Foundation

struct SoundItem {
    let id: String
    let name: String
    let fileName: String
    let category: SoundCategory
    let icon: String
}

enum SoundCategory: String, CaseIterable {
    case whiteNoise = "white_noise"
    case lullabies = "lullabies"
    case nature = "nature"
    case household = "household"
    case transport = "transport"
    
    var displayName: String {
        switch self {
        case .whiteNoise: return "Белый шум"
        case .lullabies: return "Колыбельные"
        case .nature: return "Природа"
        case .household: return "Бытовые"
        case .transport: return "Транспорт"
        }
    }
    
    var icon: String {
        switch self {
        case .whiteNoise: return "waveform.circle.fill"
        case .lullabies: return "music.note.list"
        case .nature: return "leaf.fill"
        case .household: return "house.fill"
        case .transport: return "car.fill"
        }
    }
}

class SoundLibrary {
    static let shared = SoundLibrary()
    
    let sounds: [SoundItem] = [
        // Белый шум
        SoundItem(id: "white_noise", name: "Белый шум", fileName: "white_noise", category: .whiteNoise, icon: "waveform"),
        SoundItem(id: "pink_noise", name: "Розовый шум", fileName: "pink_noise", category: .whiteNoise, icon: "waveform"),
        SoundItem(id: "brown_noise", name: "Коричневый шум", fileName: "brown_noise", category: .whiteNoise, icon: "waveform"),
        
        // Колыбельные
        SoundItem(id: "lullabie1", name: "Колыбельная 1", fileName: "lullabie1", category: .lullabies, icon: "music.note"),
        SoundItem(id: "lullabie2", name: "Колыбельная 2", fileName: "lullabie2", category: .lullabies, icon: "music.note"),
        SoundItem(id: "lullabie3", name: "Колыбельная 3", fileName: "lullabie3", category: .lullabies, icon: "music.note"),
        SoundItem(id: "lullabie4", name: "Колыбельная 4", fileName: "lullabie4", category: .lullabies, icon: "music.note"),
        SoundItem(id: "lullabie5", name: "Колыбельная 5", fileName: "lullabie5", category: .lullabies, icon: "music.note"),
        SoundItem(id: "lullabie6", name: "Колыбельная 6", fileName: "lullabie6", category: .lullabies, icon: "music.note"),
        SoundItem(id: "lullabie7", name: "Колыбельная 7", fileName: "lullabie7", category: .lullabies, icon: "music.note"),
        SoundItem(id: "lullabie8", name: "Колыбельная 8", fileName: "lullabie8", category: .lullabies, icon: "music.note"),
        
        // Природа
        SoundItem(id: "rain", name: "Дождь", fileName: "rain", category: .nature, icon: "cloud.rain.fill"),
        SoundItem(id: "ocean", name: "Океан", fileName: "ocean", category: .nature, icon: "water.waves"),
        SoundItem(id: "wind", name: "Ветер", fileName: "wind", category: .nature, icon: "wind"),
        SoundItem(id: "creek", name: "Ручей", fileName: "creek", category: .nature, icon: "drop.fill"),
        SoundItem(id: "forest", name: "Лес", fileName: "forest", category: .nature, icon: "tree.fill"),
        
        // Бытовые звуки
        SoundItem(id: "hair_dryer", name: "Фен", fileName: "hair-dryer", category: .household, icon: "tornado"),
        SoundItem(id: "vacuum", name: "Пылесос", fileName: "vacuum-cleaner", category: .household, icon: "circle.grid.cross.fill"),
        SoundItem(id: "washing", name: "Стиральная машина", fileName: "washing-machine", category: .household, icon: "washer.fill"),
        SoundItem(id: "fan", name: "Вентилятор", fileName: "fan", category: .household, icon: "fanblades.fill"),
        
        // Транспорт
        SoundItem(id: "airplane", name: "Самолет", fileName: "airplane", category: .transport, icon: "airplane"),
        SoundItem(id: "train", name: "Поезд", fileName: "train", category: .transport, icon: "tram.fill"),
        SoundItem(id: "car", name: "Автомобиль", fileName: "car", category: .transport, icon: "car.fill"),
    ]
    
    func sounds(for category: SoundCategory) -> [SoundItem] {
        return sounds.filter { $0.category == category }
    }
    
    private init() {}
}