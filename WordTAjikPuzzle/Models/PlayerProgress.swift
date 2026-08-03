//
//  PlayerProgress.swift
//  WordTAjikPuzzle
//
//  All persistent player state in one Codable struct so saving stays atomic.
//

import Foundation

struct PlayerProgress: Codable, Equatable {
    var currentLevel: Int = 1
    var highestUnlockedLevel: Int = 1
    var coins: Int = 50
    var score: Int = 0
    var completedLevelIDs: Set<Int> = []
    var unlockedAchievementIDs: Set<String> = []

    // Settings persisted alongside progress
    var soundEnabled: Bool = true
    var musicEnabled: Bool = true
    var hapticsEnabled: Bool = true

    static let initial = PlayerProgress()
}
