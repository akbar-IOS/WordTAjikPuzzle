//
//  AppViewModel.swift
//  WordTAjikPuzzle
//
//  Top-level shared state: persistent player progress, services, and
//  achievement unlocks. Injected through the SwiftUI environment.
//

import Foundation
import Combine
import SwiftUI

@MainActor
final class AppViewModel: ObservableObject {

    // MARK: - Published state

    @Published private(set) var progress: PlayerProgress

    /// Set when a fresh achievement was just unlocked — the UI shows a toast
    /// and clears it.
    @Published var newlyUnlockedAchievement: Achievement?

    // MARK: - Services

    let storage: StorageServicing
    let sound: SoundServicing
    let haptics: HapticServicing

    // MARK: - Init

    init(storage: StorageServicing? = nil,
         sound: SoundServicing? = nil,
         haptics: HapticServicing? = nil) {
        // Construct defaults inside the init body so they're evaluated on the
        // same actor as the AppViewModel.
        self.storage = storage ?? StorageService()
        self.sound = sound ?? SoundService()
        self.haptics = haptics ?? HapticService()

        let loaded = self.storage.load()
        self.progress = loaded

        // Mirror persisted settings into services.
        self.sound.isEnabled = loaded.soundEnabled
        self.sound.isMusicEnabled = loaded.musicEnabled
        self.haptics.isEnabled = loaded.hapticsEnabled
    }

    // MARK: - Derived

    var totalLevels: Int { LevelProvider.count }

    var unlockedAchievements: [Achievement] {
        Achievement.catalog.filter { progress.unlockedAchievementIDs.contains($0.id) }
    }

    // MARK: - Mutations

    /// Records progress for a freshly solved level, awards points + coins,
    /// advances the current level, and re-evaluates achievements.
    func registerLevelComplete(level: WordLevel) {
        let alreadySolved = progress.completedLevelIDs.contains(level.id)
        progress.completedLevelIDs.insert(level.id)

        if !alreadySolved {
            progress.score += level.difficulty.pointsReward
            progress.coins += level.difficulty.coinReward
        }

        // Unlock next level (don't go past the end).
        let next = min(level.id + 1, totalLevels)
        progress.highestUnlockedLevel = max(progress.highestUnlockedLevel, next)
        progress.currentLevel = next

        evaluateAchievements()
        persist()
    }

    /// Deduct coins for a hint. Returns true if the player could afford it.
    func spendCoinsForHint() -> Bool {
        guard progress.coins >= GameConstants.hintCoinCost else { return false }
        progress.coins -= GameConstants.hintCoinCost
        persist()
        return true
    }

    func setCurrentLevel(_ id: Int) {
        progress.currentLevel = max(1, min(id, totalLevels))
        persist()
    }

    func resetProgress() {
        progress = .initial
        persist()
    }

    // MARK: - Settings

    func setSound(enabled: Bool) {
        progress.soundEnabled = enabled
        sound.isEnabled = enabled
        persist()
    }

    func setMusic(enabled: Bool) {
        progress.musicEnabled = enabled
        sound.isMusicEnabled = enabled
        persist()
    }

    func setHaptics(enabled: Bool) {
        progress.hapticsEnabled = enabled
        haptics.isEnabled = enabled
        persist()
    }

    // MARK: - Achievements

    private func evaluateAchievements() {
        for achievement in Achievement.catalog
        where !progress.unlockedAchievementIDs.contains(achievement.id) {
            let value: Int
            switch achievement.metric {
            case .levelsCompleted: value = progress.completedLevelIDs.count
            case .score:           value = progress.score
            }
            if value >= achievement.goal {
                progress.unlockedAchievementIDs.insert(achievement.id)
                newlyUnlockedAchievement = achievement
            }
        }
    }

    // MARK: - Persistence

    private func persist() {
        storage.save(progress)
    }
}
