//
//  AudioManager.swift
//  Rezhimka Watch App
//
//  Created by User on 31.08.2025.
//

import Foundation
import AVFoundation
import WatchConnectivity
import WatchKit

final class AudioManager: NSObject, ObservableObject {
    static let shared = AudioManager()
    
    // MARK: - Published Properties
    @Published private(set) var isPlaying = false
    @Published private(set) var currentSound: SoundItem?
    @Published private(set) var volume: Float = 0.7
    @Published private(set) var isConnectedToPhone = false
    
    // MARK: - Private Properties
    private var audioPlayer: AVAudioPlayer?
    private let wcSession = WCSession.default
    private var messageQueue: [[String: Any]] = []
    private var runtimeSession: WKExtendedRuntimeSession?
    private var runtimeTimer: Timer?
    
    // MARK: - Init
    override private init() {
        super.init()
        setupWatchConnectivity()
        setupAudioSession()
        setupNotificationObservers()
    }
    
    // MARK: - Setup
    private func setupWatchConnectivity() {
        guard WCSession.isSupported() else {
            print("WCSession not supported.")
            return
        }
        wcSession.delegate = self
        wcSession.activate()
    }
    
    private func setupAudioSession() {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.playback,
                                         mode: .default,
                                         policy: .longFormAudio,
                                         options: [])
            try audioSession.setActive(true)
            print("Audio session setup successful")
        } catch {
            print("Failed to setup audio session: \(error)")
        }
    }
    
    private func setupNotificationObservers() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(audioSessionInterrupted),
            name: AVAudioSession.interruptionNotification,
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(audioSessionRouteChanged),
            name: AVAudioSession.routeChangeNotification,
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleExtensionDidBecomeActive),
            name: NSNotification.Name.NSExtensionHostDidBecomeActive,
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleExtensionWillResignActive),
            name: NSNotification.Name.NSExtensionHostWillResignActive,
            object: nil
        )
    }
    
    // MARK: - Notification Handlers
    @objc private func audioSessionInterrupted(_ notification: Notification) {
        guard let info = notification.userInfo,
              let typeValue = info[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: typeValue) else {
            return
        }
        
        switch type {
        case .began:
            print("Audio interruption began")
        case .ended:
            print("Audio interruption ended")
            if let optionsValue = info[AVAudioSessionInterruptionOptionKey] as? UInt {
                let options = AVAudioSession.InterruptionOptions(rawValue: optionsValue)
                if options.contains(.shouldResume) {
                    resumeAudioIfNeeded()
                }
            }
        @unknown default:
            break
        }
    }
    
    @objc private func audioSessionRouteChanged(_ notification: Notification) {
        print("Audio route changed")
    }
    
    @objc private func handleExtensionDidBecomeActive() {
        print("Extension became active")
        resumeAudioIfNeeded()
    }
    
    @objc private func handleExtensionWillResignActive() {
        print("Extension will resign active")
    }
    
    private func resumeAudioIfNeeded() {
        if let currentSound = currentSound, !isPlaying {
            print("Resuming audio playback")
            playSound(currentSound)
        }
    }
    
    // MARK: - Extended Runtime Session
    private func startExtendedRuntimeSession() {
        if runtimeSession == nil || runtimeSession?.state != .running {
            runtimeSession = WKExtendedRuntimeSession()
            runtimeSession?.delegate = self
            runtimeSession?.start(at: Date())
            print("Extended runtime session started")
        }
        
        // Запускаем таймер перезапуска каждые 2.5 часа
        runtimeTimer?.invalidate()
        runtimeTimer = Timer.scheduledTimer(withTimeInterval: 9000, repeats: true) { [weak self] _ in
            self?.restartExtendedRuntimeSession()
        }
    }
    
    private func restartExtendedRuntimeSession() {
        print("Restarting extended runtime session…")
        runtimeSession?.invalidate()
        runtimeSession = WKExtendedRuntimeSession()
        runtimeSession?.delegate = self
        runtimeSession?.start(at: Date())
    }
    
    private func stopExtendedRuntimeSession() {
        runtimeTimer?.invalidate()
        runtimeTimer = nil
        
        if runtimeSession?.state == .running {
            runtimeSession?.invalidate()
            print("Extended runtime session stopped")
        }
//        runtimeSession = nil
    }
    
    // MARK: - Audio Control
    func playSound(_ sound: SoundItem) {
        guard let url = Bundle.main.url(forResource: sound.fileName, withExtension: "m4a") else {
            print("Audio file not found: \(sound.fileName).m4a")
            return
        }
        
        do {
            try AVAudioSession.sharedInstance().setActive(true)
            
            audioPlayer?.stop()
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.delegate = self
            audioPlayer?.numberOfLoops = -1
            audioPlayer?.volume = volume
            
            audioPlayer?.prepareToPlay()
            let success = audioPlayer?.play() ?? false
            
            print("Audio player start result: \(success)")
            
            DispatchQueue.main.async {
                self.currentSound = sound
                self.isPlaying = success
            }
            
            startExtendedRuntimeSession()
            
            sendMessageToPhone([
                "action": "audio_started",
                "sound_id": sound.id,
                "sound_name": sound.name
            ])
            
        } catch {
            print("Failed to play audio: \(error)")
        }
    }
    
    func stopSound() {
        audioPlayer?.stop()
        audioPlayer = nil
        
        DispatchQueue.main.async {
            self.currentSound = nil
            self.isPlaying = false
        }
        
        stopExtendedRuntimeSession()
        
        sendMessageToPhone([
            "action": "audio_stopped"
        ])
    }
    
    func setVolume(_ newVolume: Float) {
        DispatchQueue.main.async {
            self.volume = newVolume
        }
        audioPlayer?.volume = newVolume
        
        sendMessageToPhone([
            "action": "volume_changed",
            "volume": newVolume
        ])
    }
    
    // MARK: - Messaging
    private func sendMessageToPhone(_ message: [String: Any]) {
        guard WCSession.isSupported() else { return }
        
        if wcSession.isReachable {
            wcSession.sendMessage(message, replyHandler: nil) { error in
                print("Failed to send message: \(error.localizedDescription)")
            }
        } else {
            messageQueue.append(message)
        }
    }
    
    private func flushMessageQueue() {
        guard wcSession.isReachable, !messageQueue.isEmpty else { return }
        
        let queuedMessages = messageQueue
        messageQueue.removeAll()
        
        for msg in queuedMessages {
            wcSession.sendMessage(msg, replyHandler: nil) { error in
                print("Failed to send queued message: \(error.localizedDescription)")
            }
        }
    }
    
    // MARK: - Handling Incoming Messages
    private func handleMessageFromPhone(_ message: [String: Any]) {
        guard let action = message["action"] as? String else { return }
        
        switch action {
        case "play_sound":
            if let soundId = message["sound_id"] as? String,
               let sound = SoundLibrary.shared.sounds.first(where: { $0.id == soundId }) {
                playSound(sound)
            }
        case "stop_sound":
            stopSound()
        case "set_volume":
            if let volDouble = message["volume"] as? Double {
                setVolume(Float(volDouble))
            } else if let volFloat = message["volume"] as? Float {
                setVolume(volFloat)
            }
        default:
            break
        }
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}

// MARK: - AVAudioPlayerDelegate
extension AudioManager: AVAudioPlayerDelegate {
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        print("Audio player finished playing, success: \(flag)")
        if !flag {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.resumeAudioIfNeeded()
            }
        }
    }
    
    func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        print("Audio player decode error: \(error?.localizedDescription ?? "Unknown")")
    }
}

// MARK: - WCSessionDelegate
extension AudioManager: WCSessionDelegate {
    func session(_ session: WCSession,
                 activationDidCompleteWith activationState: WCSessionActivationState,
                 error: Error?) {
        DispatchQueue.main.async {
            self.isConnectedToPhone = (activationState == .activated && session.isReachable)
        }
        if let error = error {
            print("WCSession activation error: \(error.localizedDescription)")
        }
    }
    
    func sessionReachabilityDidChange(_ session: WCSession) {
        DispatchQueue.main.async {
            self.isConnectedToPhone = session.isReachable
        }
        if session.isReachable {
            flushMessageQueue()
        }
    }
    
    func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
        DispatchQueue.main.async {
            self.handleMessageFromPhone(message)
        }
    }
    
    func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String : Any]) {
        DispatchQueue.main.async {
            self.handleMessageFromPhone(applicationContext)
        }
    }
}

// MARK: - WKExtendedRuntimeSessionDelegate
extension AudioManager: WKExtendedRuntimeSessionDelegate {
    func extendedRuntimeSessionDidInvalidate(_ extendedRuntimeSession: WKExtendedRuntimeSession) {
            print("❌ Session invalidated: \(extendedRuntimeSession)")
            runtimeSession = nil

            // если нужно держать звук бесконечно:
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                self.startExtendedRuntimeSession()
            }
        }
       
    func extendedRuntimeSessionDidStart(_ extendedRuntimeSession: WKExtendedRuntimeSession) {
        print("Extended runtime session did start")
    }
    
    func extendedRuntimeSessionWillExpire(_ extendedRuntimeSession: WKExtendedRuntimeSession) {
        print("Extended runtime session will expire soon")
        // можно уведомить пользователя или подстраховать перезапуском
        restartExtendedRuntimeSession()
    }
    
    func extendedRuntimeSession(_ extendedRuntimeSession: WKExtendedRuntimeSession,
                                didInvalidateWith reason: WKExtendedRuntimeSessionInvalidationReason,
                                error: Error?) {
        print("Extended runtime session invalidated: \(reason), error: \(error?.localizedDescription ?? "none")")
        if isPlaying {
            restartExtendedRuntimeSession()
        }
    }
}
