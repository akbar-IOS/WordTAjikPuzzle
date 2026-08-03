//
//  WordLevel.swift
//  WordTAjikPuzzle
//
//  A single puzzle: target word, its pre-scrambled letters, and a tier.
//  Decoded as-is from the bundled levels.json catalog.
//

import Foundation

enum Difficulty: String, Codable, CaseIterable {
    case easy
    case medium
    case hard
    case expert

    /// Score awarded for solving a level of this difficulty.
    var pointsReward: Int {
        switch self {
        case .easy:   return 10
        case .medium: return 25
        case .hard:   return 50
        case .expert: return 100
        }
    }

    /// Coins awarded for solving a level of this difficulty.
    var coinReward: Int {
        switch self {
        case .easy:   return 5
        case .medium: return 12
        case .hard:   return 25
        case .expert: return 50
        }
    }

    /// Human-readable label shown in the UI.
    var localizedLabel: String {
        switch self {
        case .easy:   return "Осон"
        case .medium: return "Миёна"
        case .hard:   return "Душвор"
        case .expert: return "Устод"
        }
    }
}

struct WordLevel: Identifiable, Equatable, Codable {
    let id: Int
    let word: String
    let scrambledLetters: [String]
    let difficulty: Difficulty

    /// Letters of the target split as individual grapheme strings — preserves
    /// composed characters like Ӯ, Ӣ, Ҷ, Ҳ.
    var letters: [String] {
        word.map { String($0) }
    }
}
