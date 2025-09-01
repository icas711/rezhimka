//
//  WatchAudioManager.swift
//  Rezhimka
//
//  Created by User on 31.08.2025.
//


import Foundation
import AVFoundation
import WatchConnectivity

class WatchAudioManager: NSObject {
    private let engine = AVAudioEngine()
    
    func startStreaming() {
        let input = engine.inputNode
        let format = AVAudioFormat(commonFormat: .pcmFormatInt16, sampleRate: 44100, channels: 1, interleaved: true)!
        
        input.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
            guard let channelData = buffer.int16ChannelData else { return }
            
            let frameLength = Int(buffer.frameLength)
            let data = Data(
                bytes: channelData[0],
                count: frameLength * MemoryLayout<Int16>.size
            )
            
            WCSession.default.sendMessageData(data, replyHandler: nil, errorHandler: nil)
        }
        
        try? engine.start()
    }
    
    func stopStreaming() {
        engine.stop()
        engine.inputNode.removeTap(onBus: 0)
    }
}