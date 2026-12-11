//
//  SoundManager.swift
//  GlobalPillTimer
//

import AppKit
import AVFoundation
import Foundation
import Observation

@MainActor
@Observable
final class SoundManager {
    var isSoundEnabled: Bool = true

    @ObservationIgnored
    private var activePlayer: AVAudioPlayer?

    @ObservationIgnored
    private var activeSystemSound: NSSound?

    private static let supportedExtensions = ["mp3", "wav", "aiff", "m4a"]

    func playStart() {
        guard isSoundEnabled else { return }
        playCue(
            bundledResourceNames: ["start", "timer-start"],
            systemSoundName: "Pop",
            systemFallbackFile: "/System/Library/Sounds/Pop.aiff",
            volume: 0.75
        )
    }

    func playCompletion() {
        guard isSoundEnabled else { return }
        playCue(
            bundledResourceNames: ["complete", "completion", "timer-complete"],
            systemSoundName: "Glass",
            systemFallbackFile: "/System/Library/Sounds/Glass.aiff",
            volume: 0.95
        )
    }

    private func playCue(
        bundledResourceNames: [String],
        systemSoundName: String,
        systemFallbackFile: String,
        volume: Float
    ) {
        if let bundledURL = findBundledAudioURL(names: bundledResourceNames),
           playWithAVAudioPlayer(url: bundledURL, volume: volume) {
            return
        }

        playSystemSound(named: systemSoundName, fallbackPath: systemFallbackFile, volume: volume)
    }

    private func findBundledAudioURL(names: [String]) -> URL? {
        for name in names {
            for ext in Self.supportedExtensions {
                if let url = Bundle.main.url(forResource: name, withExtension: ext) {
                    return url
                }
            }
        }
        return nil
    }

    private func playWithAVAudioPlayer(url: URL, volume: Float) -> Bool {
        do {
            activePlayer?.stop()
            let player = try AVAudioPlayer(contentsOf: url)
            player.volume = volume
            player.prepareToPlay()
            activePlayer = player
            return player.play()
        } catch {
            return false
        }
    }

    private func playSystemSound(named name: String, fallbackPath: String, volume: Float) {
        activeSystemSound?.stop()

        let sound: NSSound?
        if let namedSound = NSSound(named: NSSound.Name(name)) {
            sound = (namedSound.copy() as? NSSound) ?? namedSound
        } else {
            let url = URL(fileURLWithPath: fallbackPath)
            sound = NSSound(contentsOf: url, byReference: true)
        }

        guard let sound else { return }
        sound.volume = volume
        sound.currentTime = 0
        activeSystemSound = sound
        sound.play()
    }
}
