//
//  SoundService.swift
//  WordTAjikPuzzle
//
//  Plays short feedback tones using system sounds. We avoid bundling audio
//  assets so the app stays light, but the API is shaped so a future drop-in
//  of custom AVAudioPlayer files won't require call-site changes.
//

import AudioToolbox
import UIKit

enum GameSound {
    case correct
    case wrong
    case tap
    case levelUp
    case coin

    /// Map to system sound IDs. These are baked into iOS so they are always
    /// available and require no bundled resources.
    fileprivate var systemID: SystemSoundID {
        switch self {
        case .correct:  return 1407   // chime up
        case .wrong:    return 1053   // low buzz
        case .tap:      return 1104   // tock
        case .levelUp:  return 1025   // bright fanfare
        case .coin:     return 1057   // coin chime
        }
    }
}

protocol SoundServicing: AnyObject {
    func play(_ sound: GameSound)
    var isEnabled: Bool { get set }
    var isMusicEnabled: Bool { get set }
}

final class SoundService: SoundServicing {
    var isEnabled: Bool = true
    var isMusicEnabled: Bool = true

    func play(_ sound: GameSound) {
        guard isEnabled else { return }
        AudioServicesPlaySystemSound(sound.systemID)
    }
}
