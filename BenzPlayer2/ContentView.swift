import SwiftUI
import MediaPlayer
import Combine

struct ContentView: View {
    @StateObject private var audioSessionManager = AudioSessionManager.shared
    @StateObject private var musicPlayerManager = MusicPlayerManager.shared
    
    var body: some View {
        ZStack {
            // Background
            Color.black
                .ignoresSafeArea()
            
            VStack(spacing: 40) {
                // Header / Status
                VStack(spacing: 8) {
                    Text("BenzPlayer")
                        .font(.headline)
                        .foregroundColor(.gray)
                    
                    if audioSessionManager.isHFPModeActive {
                        Text("HFP Connected")
                            .font(.caption)
                            .foregroundColor(.green)
                            .padding(6)
                            .background(Color.green.opacity(0.2))
                            .cornerRadius(4)
                    } else {
                        Text("Normal Audio")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                .padding(.top, 20)
                
                // Song Info
                VStack(spacing: 16) {
                    Text(musicPlayerManager.currentTitle)
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .padding(.horizontal)
                    
                    Text(musicPlayerManager.currentArtist)
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .lineLimit(1)
                }
                
                Spacer()
                
                // Controls
                HStack(spacing: 40) {
                    Button(action: {
                        musicPlayerManager.skipToPrevious()
                    }) {
                        Image(systemName: "backward.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.white)
                            .frame(width: 80, height: 80)
                            .background(Color.white.opacity(0.1))
                            .clipShape(Circle())
                    }
                    
                    Button(action: {
                        musicPlayerManager.togglePlayPause()
                    }) {
                        Image(systemName: musicPlayerManager.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.black)
                            .frame(width: 100, height: 100)
                            .background(Color.white)
                            .clipShape(Circle())
                    }
                    
                    Button(action: {
                        musicPlayerManager.skipToNext()
                    }) {
                        Image(systemName: "forward.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.white)
                            .frame(width: 80, height: 80)
                            .background(Color.white.opacity(0.1))
                            .clipShape(Circle())
                    }
                }
                
                Spacer()
                
                // HFP Toggle
                Toggle(isOn: Binding(
                    get: { audioSessionManager.isHFPModeActive },
                    set: { isActive in
                        if isActive {
                            audioSessionManager.activateHFPConnection()
                        } else {
                            audioSessionManager.deactivateHFPConnection()
                        }
                    }
                )) {
                    Text("Bluetooth Call Mode (HFP)")
                        .font(.body)
                        .foregroundColor(.white)
                }
                .padding()
                .background(Color.gray.opacity(0.2))
                .cornerRadius(12)
                .padding(.horizontal)
                
                // Permission Button if needed usually handled automatically but good to have manual trigger
                Button("Update Library Access") {
                    musicPlayerManager.requestPermission()
                }
                .font(.footnote)
                .foregroundColor(.gray)
                .padding(.bottom)
            }
        }
        .onAppear {
            musicPlayerManager.requestPermission()
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
