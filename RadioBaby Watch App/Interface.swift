//
//  Interface.swift
//  Rezhimka
//
//  Created by User on 31.08.2025.
//


import WatchKit
import WatchConnectivity

class Interface: NSObject, WCSessionDelegate {
    private let audioManager = WatchAudioManager()
    
    override init() {
        super.init()
        if WCSession.isSupported() {
            let session = WCSession.default
            session.delegate = self
            session.activate()
        }
    }
    
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {}
    
    func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
        if message["command"] as? String == "startAudio" {
            audioManager.startStreaming()
        } else if message["command"] as? String == "stopAudio" {
            audioManager.stopStreaming()
        }
    }
}
