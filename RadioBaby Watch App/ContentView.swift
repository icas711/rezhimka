//
//  ContentView.swift
//  RadioBaby Watch App
//
//  Created by User on 31.08.2025.
//

import SwiftUI


struct ContentView: View {
    @StateObject private var audioManager = AudioManager.shared
    @State private var selectedCategory: SoundCategory = .whiteNoise
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header с текущим статусом
                HeaderView()
                
                // Основной контент
                TabView(selection: $selectedCategory) {
                    ForEach(SoundCategory.allCases, id: \.self) { category in
                        CategoryView(category: category)
                            .tag(category)
                    }
                }
                .tabViewStyle(.page)
                .indexViewStyle(.page(backgroundDisplayMode: .automatic))
            }
        }
        .navigationBarHidden(true)
    }
}

struct HeaderView: View {
    @ObservedObject var audioManager = AudioManager.shared
    
    var body: some View {
        VStack(spacing: 4) {
            HStack {
//                Image(systemName: audioManager.isConnectedToPhone ? "iphone.and.arrow.forward" : "iphone.slash")
//                    .foregroundColor(audioManager.isConnectedToPhone ? .green : .red)
                
                Spacer()
                
                Text("Режимка")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button(action: {
                    if audioManager.isPlaying {
                        audioManager.stopSound()
                    }
                }) {
                    Image(systemName: audioManager.isPlaying ? "stop.fill" : "moon.fill")
                        .foregroundColor(audioManager.isPlaying ? .red : .blue)
                        .fixedSize()
                        .padding(.horizontal, 8)
                        .padding(.vertical, 8)
                }
            }
            .buttonStyle(.plain)
            .padding(.horizontal,8)
            .padding(.top, 8)
            
            if audioManager.isPlaying, let currentSound = audioManager.currentSound {
                Text(currentSound.name)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
        }
        .padding(.bottom, 8)
        .background(Color.black.opacity(0.1))
    }
}

struct CategoryView: View {
    let category: SoundCategory
    @ObservedObject var audioManager = AudioManager.shared
    
    var body: some View {
        VStack(spacing: 8) {
            // Название категории
            Text(category.displayName)
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            // Сетка звуков
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 6) {
                ForEach(SoundLibrary.shared.sounds(for: category), id: \.id) { sound in
                    SoundButton(sound: sound)
                }
            }
            .padding(.horizontal, 8)
            
            // Управление громкостью (только если что-то играет)
            if audioManager.isPlaying {
                VolumeControl()
            }
            
            Spacer()
        }
    }
}

struct SoundButton: View {
    let sound: SoundItem
    @ObservedObject var audioManager = AudioManager.shared
    
    private var isCurrentlyPlaying: Bool {
        audioManager.isPlaying && audioManager.currentSound?.id == sound.id
    }
    
    var body: some View {
        Button(action: {
            if isCurrentlyPlaying {
                audioManager.stopSound()
            } else {
                audioManager.playSound(sound)
            }
        }) {
            VStack(spacing: 4) {
                Image(systemName: sound.icon)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(isCurrentlyPlaying ? .white : .primary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 60)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isCurrentlyPlaying ? Color.blue : Color.gray.opacity(0.2))
            )
        }
        .buttonStyle(.plain)
    }
}

struct VolumeControl: View {
    @ObservedObject var audioManager = AudioManager.shared
    
    var body: some View {
        VStack(spacing: 4) {
            HStack {
                Image(systemName: "speaker.fill")
                    .foregroundColor(.secondary)
                    .font(.caption)
                
                Slider(value: Binding(
                    get: { Double(audioManager.volume) },
                    set: { audioManager.setVolume(Float($0)) }
                ), in: 0...1)
                
                Image(systemName: "speaker.wave.3.fill")
                    .foregroundColor(.secondary)
                    .font(.caption)
            }
            .padding(.horizontal, 16)
        }
    }
}
