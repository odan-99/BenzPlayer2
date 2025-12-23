import SwiftUI
import Combine

#if os(iOS)
import AVFoundation

@MainActor
class AudioSessionManager: ObservableObject {
    static let shared = AudioSessionManager()
    
    @Published var isHFPModeActive: Bool = false
    
    private init() {}
    
    func activateHFPConnection() {
        let session = AVAudioSession.sharedInstance()
        do {
            // Category: .playAndRecord is required for voice chat/HFP
            // Mode: .voiceChat optimizes for bidirectional voice.
            // Options: .allowBluetoothHFP is critical for HFP routing.
            // Note: Consider whether to use .mixWithOthers or .duckOthers. For HFP that should take focus,
            // you may prefer removing .mixWithOthers or using .duckOthers instead.
            try session.setCategory(.playAndRecord, mode: .voiceChat, options: [.allowBluetoothHFP, .mixWithOthers])
            
            // Set active
            try session.setActive(true, options: .notifyOthersOnDeactivation)
            
            DispatchQueue.main.async {
                self.isHFPModeActive = true
            }
            print("Audio Session Activated: HFP Mode")
        } catch {
            print("Failed to activate audio session: \(error)")
        }
    }
    
    func deactivateHFPConnection() {
        let session = AVAudioSession.sharedInstance()
        do {
            // Deactivate current session; optionally reset to playback for normal (non-voice) audio.
            // If you want callers to decide the next category, you can remove the reset below.
            try session.setActive(false, options: .notifyOthersOnDeactivation)
            try session.setCategory(.playback, mode: .default)
            try session.setActive(true) // Re-activate as normal playback
            
            DispatchQueue.main.async {
                self.isHFPModeActive = false
            }
            print("Audio Session Deactivated: HFP Mode ended")
        } catch {
            print("Failed to deactivate audio session: \(error)")
        }
    }
}
#else
@MainActor
class AudioSessionManager: ObservableObject {
    static let shared = AudioSessionManager()
    @Published var isHFPModeActive: Bool = false
    func activateHFPConnection() { print("Not available on macOS") }
    func deactivateHFPConnection() { print("Not available on macOS") }
}
#endif

