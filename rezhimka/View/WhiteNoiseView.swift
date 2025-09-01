//
//  WhiteNoiseView.swift
//  Rezhimka
//
//  Created by User on 31.08.2025.
//

import SwiftUI

struct WhiteNoiseView: View {
    @StateObject private var audioManager = AudioManager()
    @State private var selectedCategory: SoundCategory = .whiteNoise
    @State private var timerMinutes: Double = 0
    
    var body: some View {
        NavigationStack {
            VStack {
                Picker("Категория", selection: $selectedCategory) {
                    ForEach(SoundCategory.allCases, id: \.self) { category in
                        Text(category.rawValue)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding()
                
                List(SoundLibrary.sounds(for: selectedCategory)) { sound in
                    HStack {
                        Text(sound.displayName)
                        Spacer()
                        if audioManager.isPlaying {
                            Button("Стоп") { audioManager.stop() }
                        } else {
                            Button("Старт") {
                                let duration = timerMinutes > 0 ? timerMinutes * 60 : nil
                                audioManager.play(sound: sound, duration: duration)
                            }
                        }
                    }
                }
                
                HStack {
                    Text("Таймер: \(Int(timerMinutes)) мин")
                    Slider(value: $timerMinutes, in: 0...120, step: 1)
                }
                .padding()
            }
            .navigationTitle("Звуки для сна")
        }
    }
}
