//
//  AudioManager.swift
//  Rezhimka
//
//  Created by User on 31.08.2025.
//


import AVFoundation

class AudioManager: ObservableObject {
    @Published var isPlaying = false
    private var audioPlayer: AVAudioPlayer?
    private var stopTimer: Timer?
    
    init() {
        setupAudioSession()
    }
    
    private func setupAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            print("Ошибка настройки аудио сессии: \(error)")
        }
    }
    
    func play(sound: SoundItem, duration: TimeInterval? = nil) {
        stop()
        
        guard let url = sound.fileURL else { return }
        
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.numberOfLoops = -1
            audioPlayer?.play()
            isPlaying = true
            
            if let duration = duration {
                stopTimer?.invalidate()
                stopTimer = Timer.scheduledTimer(withTimeInterval: duration, repeats: false) { [weak self] _ in
                    self?.stop()
                }
            }
        } catch {
            print("Ошибка воспроизведения: \(error)")
        }
    }
    
    func stop() {
        audioPlayer?.stop()
        audioPlayer = nil
        stopTimer?.invalidate()
        stopTimer = nil
        isPlaying = false
    }
}
