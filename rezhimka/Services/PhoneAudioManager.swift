import Foundation
import AVFoundation
import WatchConnectivity

class PhoneAudioManager: NSObject, ObservableObject, WCSessionDelegate {
    @Published var isListening = false
    
    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    
    // Принимаем Int16, но воспроизводим Float32
    private let inputFormat = AVAudioFormat(commonFormat: .pcmFormatInt16,
                                            sampleRate: 44100,
                                            channels: 1,
                                            interleaved: true)!
    
    private let outputFormat = AVAudioFormat(commonFormat: .pcmFormatFloat32,
                                             sampleRate: 44100,
                                             channels: 1,
                                             interleaved: false)!
    
    override init() {
        super.init()
        if WCSession.isSupported() {
            let session = WCSession.default
            session.delegate = self
            session.activate()
        }
        setupAudioEngine()
    }
    
    private func setupAudioEngine() {
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: outputFormat)
        try? engine.start()
        player.play()
    }
    
    func startListening() {
        isListening = true
        WCSession.default.sendMessage(["command": "startAudio"], replyHandler: nil, errorHandler: nil)
    }
    
    func stopListening() {
        isListening = false
        WCSession.default.sendMessage(["command": "stopAudio"], replyHandler: nil, errorHandler: nil)
    }
    
    // MARK: - WCSessionDelegate
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {}
    func sessionDidBecomeInactive(_ session: WCSession) {}
    func sessionDidDeactivate(_ session: WCSession) { session.activate() }
    
    func session(_ session: WCSession, didReceiveMessageData messageData: Data) {
        let frameCount = UInt32(messageData.count) / UInt32(inputFormat.streamDescription.pointee.mBytesPerFrame)
        
        // Буфер под Int16
        guard let int16Buffer = AVAudioPCMBuffer(pcmFormat: inputFormat, frameCapacity: frameCount) else { return }
        int16Buffer.frameLength = frameCount
        
        messageData.withUnsafeBytes { rawBuffer in
            let src = rawBuffer.bindMemory(to: Int16.self)
            int16Buffer.int16ChannelData![0].assign(from: src.baseAddress!, count: Int(frameCount))
        }
        
        // Конвертируем в Float32
        guard let floatBuffer = AVAudioPCMBuffer(pcmFormat: outputFormat, frameCapacity: frameCount) else { return }
        floatBuffer.frameLength = frameCount
        
        let src = int16Buffer.int16ChannelData![0]
        let dst = floatBuffer.floatChannelData![0]
        
        for i in 0..<Int(frameCount) {
            dst[i] = Float(src[i]) / Float(Int16.max) // нормализация [-1,1]
        }
        
        player.scheduleBuffer(floatBuffer, completionHandler: nil)
    }
}
