import MediaPlayer
import SwiftUI
import Combine

#if os(iOS)
class MusicPlayerManager: ObservableObject {
    static let shared = MusicPlayerManager()
    
    private let player = MPMusicPlayerController.applicationMusicPlayer
    
    @Published var currentTitle: String = "Not Playing"
    @Published var currentArtist: String = ""
    @Published var isPlaying: Bool = false
    
    // Timer to observe playback state changes
    private var timer: Timer?
    
    // ... (rest of the original code, but I need to make sure I don't delete it or I copy it correctly)
    // Actually, I will just wrap the class body or use a cleaner replace since I have the layout.
    // Let's rewrite the whole file content to be safe and clean.
    
    private init() {
        // Request authorization on init or on first usage usually.
        // For simplicity, we assume we might need to trigger this explicitly or handle status.
        setupNotifications()
    }
    
    deinit {
        timer?.invalidate()
        NotificationCenter.default.removeObserver(self)
    }
    
    private func setupNotifications() {
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(handlePlaybackStateChange),
                                               name: .MPMusicPlayerControllerPlaybackStateDidChange,
                                               object: player)
        
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(handleNowPlayingItemChange),
                                               name: .MPMusicPlayerControllerNowPlayingItemDidChange,
                                               object: player)
        
        player.beginGeneratingPlaybackNotifications()
    }
    
    func requestPermission() {
        MPMediaLibrary.requestAuthorization { status in
            DispatchQueue.main.async {
                switch status {
                case .authorized:
                    self.updateState()
                case .denied, .restricted:
                    self.currentTitle = "Access Denied"
                case .notDetermined:
                    self.currentTitle = "Connect to Library"
                @unknown default:
                    break
                }
            }
        }
    }
    
    func play() {
        player.play()
        isPlaying = true
    }
    
    func pause() {
        player.pause()
        isPlaying = false
    }
    
    func togglePlayPause() {
        if player.playbackState == .playing {
            pause()
        } else {
            play()
        }
    }
    
    func skipToNext() {
        player.skipToNextItem()
    }
    
    func skipToPrevious() {
        if player.currentPlaybackTime > 3.0 {
            player.skipToBeginning()
        } else {
            player.skipToPreviousItem()
        }
    }
    
    @objc private func handlePlaybackStateChange() {
        DispatchQueue.main.async {
            self.isPlaying = (self.player.playbackState == .playing)
        }
    }
    
    @objc private func handleNowPlayingItemChange() {
        DispatchQueue.main.async {
            self.updateTrackInfo()
        }
    }
    
    private func updateState() {
        updateTrackInfo()
        isPlaying = (player.playbackState == .playing)
    }
    
    private func updateTrackInfo() {
        if let item = player.nowPlayingItem {
            currentTitle = item.title ?? "Unknown Title"
            currentArtist = item.artist ?? "Unknown Artist"
        } else {
            currentTitle = "Not Playing"
            currentArtist = ""
        }
    }
}
#else
class MusicPlayerManager: ObservableObject {
    static let shared = MusicPlayerManager()
    @Published var currentTitle: String = "Not Playing (iOS Only)"
    @Published var currentArtist: String = ""
    @Published var isPlaying: Bool = false
    
    func requestPermission() {}
    func play() {}
    func pause() {}
    func togglePlayPause() {}
    func skipToNext() {}
    func skipToPrevious() {}
}
#endif
