import AVFoundation
import Combine
import SwiftUI

class AudioService: ObservableObject {
    private var audioPlayers: [String: AVAudioPlayer] = [:]
    private var currentPlayer: AVAudioPlayer?
    
    @Published var isPlaying: Bool = false
    @Published var currentAudioName: String = ""
    
    init() {
        configureAudioSession()
    }
    
    private func configureAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Failed to configure audio session: \(error)")
        }
    }
    
    func preloadAudio(named name: String, withExtension ext: String = "opus") {
        guard let url = Bundle.main.url(forResource: name, withExtension: ext) else {
            print("Audio file not found: \(name).\(ext)")
            return
        }
        
        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.prepareToPlay()
            audioPlayers[name] = player
        } catch {
            print("Failed to load audio: \(error)")
        }
    }
    
    func playAudio(named name: String, withExtension ext: String = "opus", loop: Bool = false) {
        if let player = audioPlayers[name] {
            player.currentTime = 0
            player.numberOfLoops = loop ? -1 : 0
            player.play()
            currentPlayer = player
            currentAudioName = name
            isPlaying = true
        } else {
            guard let url = Bundle.main.url(forResource: name, withExtension: ext) else {
                print("Audio file not found: \(name).\(ext)")
                return
            }
            
            do {
                let player = try AVAudioPlayer(contentsOf: url)
                player.numberOfLoops = loop ? -1 : 0
                player.delegate = self
                player.play()
                audioPlayers[name] = player
                currentPlayer = player
                currentAudioName = name
                isPlaying = true
            } catch {
                print("Failed to play audio: \(error)")
            }
        }
    }
    
    func stopAudio() {
        currentPlayer?.stop()
        currentPlayer = nil
        isPlaying = false
        currentAudioName = ""
    }
    
    func pauseAudio() {
        currentPlayer?.pause()
        isPlaying = false
    }
    
    func resumeAudio() {
        currentPlayer?.play()
        isPlaying = true
    }
    
    func setVolume(_ volume: Float) {
        currentPlayer?.volume = volume
    }
    
    func stopAllAudio() {
        audioPlayers.values.forEach { $0.stop() }
        currentPlayer = nil
        isPlaying = false
        currentAudioName = ""
    }
}

extension AudioService: AVAudioPlayerDelegate {
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        if currentPlayer === player {
            isPlaying = false
            currentAudioName = ""
        }
    }
}
