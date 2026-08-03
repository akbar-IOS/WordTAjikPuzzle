//
//  GameViewModel.swift
//  WordTAjikPuzzle
//
//  Per-game-session state machine: which tiles are scrambled, which are in
//  answer slots, animations, hints, and win detection.
//

import Foundation
import Combine
import SwiftUI

@MainActor
final class GameViewModel: ObservableObject {

    // MARK: - Inputs

    private unowned let app: AppViewModel

    // MARK: - Level state

    @Published private(set) var level: WordLevel

    /// A single letter on the screen — either sitting in the scrambled pool
    /// or placed in an answer slot. Each tile keeps a stable identity so
    /// animations track it across moves.
    struct TileItem: Identifiable, Equatable {
        let id: UUID
        let letter: String
    }

    /// Scrambled pool. Used tiles are nil so the layout stays stable as the
    /// player picks letters.
    @Published private(set) var poolTiles: [TileItem?] = []

    /// Answer slots — index 0 is leftmost. nil means empty.
    @Published private(set) var answerTiles: [TileItem?] = []

    // MARK: - Feedback animations

    @Published var showCorrectFlash: Bool = false
    @Published var showWrongFlash: Bool = false
    @Published var shakeAnswer: Bool = false
    @Published var showConfetti: Bool = false
    @Published var showLevelComplete: Bool = false

    /// Slot indices currently being revealed by a hint.
    @Published private(set) var revealedHintIndices: Set<Int> = []

    /// User-visible message describing the last action result.
    @Published var statusMessage: String? = nil

    // MARK: - Init

    init(app: AppViewModel, level: WordLevel) {
        self.app = app
        self.level = level
        resetBoard(for: level)
    }

    // MARK: - Derived

    var allSlotsFilled: Bool {
        answerTiles.allSatisfy { $0 != nil }
    }

    /// Overall progress across the whole game (0...1).
    var overallProgress: Double {
        Double(app.progress.completedLevelIDs.count) / Double(max(1, LevelProvider.count))
    }

    // MARK: - Level switching

    func loadLevel(_ newLevel: WordLevel) {
        self.level = newLevel
        self.showLevelComplete = false
        self.showConfetti = false
        self.statusMessage = nil
        self.revealedHintIndices = []
        resetBoard(for: newLevel)
    }

    private func resetBoard(for level: WordLevel) {
        let target = level.letters
        // Prefer the canonical scrambled order shipped in levels.json so the
        // first reveal of a level is deterministic across launches; fall back
        // to a fresh shuffle if the JSON entry is malformed.
        var scrambled: [String] = {
            if level.scrambledLetters.count == target.count,
               level.scrambledLetters.sorted() == target.sorted() {
                return level.scrambledLetters
            }
            return target.shuffled()
        }()
        // Guard against landing on the already-solved order for tiny words.
        if target.count > 1 && scrambled == target {
            scrambled.swapAt(0, scrambled.count - 1)
        }
        poolTiles = scrambled.map { TileItem(id: UUID(), letter: $0) }
        answerTiles = Array(repeating: nil, count: target.count)
    }

    // MARK: - Player actions

    /// Move a tile from the scrambled pool into the next empty answer slot.
    func tapPoolTile(at poolIndex: Int) {
        guard poolTiles.indices.contains(poolIndex),
              let tile = poolTiles[poolIndex] else { return }
        guard let emptySlot = answerTiles.firstIndex(where: { $0 == nil }) else { return }

        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            answerTiles[emptySlot] = tile
            poolTiles[poolIndex] = nil
        }
        app.haptics.fire(.light)
        app.sound.play(.tap)
    }

    /// Send a tile back from an answer slot into the first empty pool spot.
    func tapAnswerTile(at slotIndex: Int) {
        guard answerTiles.indices.contains(slotIndex),
              let tile = answerTiles[slotIndex] else { return }
        // Hint-revealed letters are pinned in place.
        guard !revealedHintIndices.contains(slotIndex) else { return }

        guard let emptyPool = poolTiles.firstIndex(where: { $0 == nil }) else { return }
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            poolTiles[emptyPool] = tile
            answerTiles[slotIndex] = nil
        }
        app.haptics.fire(.light)
        app.sound.play(.tap)
    }

    /// Re-randomize the scrambled pool without touching the answer slots.
    func shuffle() {
        let present = poolTiles.compactMap { $0 }
        guard present.count > 1 else { return }
        var shuffled = present.shuffled()
        if shuffled.map(\.letter) == present.map(\.letter) {
            shuffled.swapAt(0, shuffled.count - 1)
        }
        var idx = 0
        var newPool: [TileItem?] = []
        for slot in poolTiles {
            if slot == nil { newPool.append(nil) }
            else {
                newPool.append(shuffled[idx])
                idx += 1
            }
        }
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            poolTiles = newPool
        }
        app.haptics.fire(.selection)
        app.sound.play(.tap)
    }

    /// Validate the current answer against the level word.
    func checkAnswer() {
        guard allSlotsFilled else {
            statusMessage = "Аввал ҳамаи ҳарфҳоро ҷой кунед"
            app.haptics.fire(.warning)
            return
        }
        let candidate = answerTiles.compactMap { $0?.letter }.joined()
        if candidate == level.word {
            handleCorrect()
        } else {
            handleWrong()
        }
    }

    /// Spend coins to reveal the next missing correct letter in place.
    @discardableResult
    func useHint() -> Bool {
        // Find the leftmost slot whose contents don't match the target.
        let targetLetters = level.letters
        guard let slot = (0..<targetLetters.count).first(where: { idx in
            answerTiles[idx]?.letter != targetLetters[idx]
        }) else {
            statusMessage = "Ҷавоб тайёр аст — Санҷишро пахш кунед"
            return false
        }

        guard app.spendCoinsForHint() else {
            statusMessage = "Тангаҳои шумо барои кӯмак басанда нест"
            app.haptics.fire(.warning)
            return false
        }

        // If there's a wrong tile in that slot, kick it back to the pool first.
        if let occupant = answerTiles[slot] {
            if let poolSpot = poolTiles.firstIndex(where: { $0 == nil }) {
                poolTiles[poolSpot] = occupant
            }
            answerTiles[slot] = nil
        }

        // Place the correct letter — preferably pulling from the pool to
        // keep tile identity consistent.
        let target = targetLetters[slot]
        if let poolIdx = poolTiles.firstIndex(where: { $0?.letter == target }) {
            let tile = poolTiles[poolIdx]
            poolTiles[poolIdx] = nil
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                answerTiles[slot] = tile
            }
        } else {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                answerTiles[slot] = TileItem(id: UUID(), letter: target)
            }
        }

        revealedHintIndices.insert(slot)
        app.haptics.fire(.medium)
        app.sound.play(.coin)
        statusMessage = nil
        return true
    }

    /// Advance to the next level if one exists.
    @discardableResult
    func goToNextLevel() -> Bool {
        let nextID = level.id + 1
        guard let next = LevelProvider.level(id: nextID) else { return false }
        app.setCurrentLevel(nextID)
        loadLevel(next)
        return true
    }

    // MARK: - Outcome handlers

    private func handleCorrect() {
        app.sound.play(.correct)
        app.haptics.fire(.success)
        withAnimation(.easeOut(duration: 0.25)) {
            showCorrectFlash = true
        }
        statusMessage = "Офарин! +\(level.difficulty.pointsReward) хол"

        app.registerLevelComplete(level: level)

        // Bigger celebration for tougher levels and every 5th level.
        let celebrate = level.difficulty == .hard || level.id % 5 == 0
        if celebrate {
            app.sound.play(.levelUp)
            withAnimation { showConfetti = true }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { [weak self] in
            withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
                self?.showCorrectFlash = false
                self?.showLevelComplete = true
            }
        }
    }

    private func handleWrong() {
        app.sound.play(.wrong)
        app.haptics.fire(.error)
        statusMessage = "Нодуруст — боз кӯшиш кунед"
        withAnimation(.easeOut(duration: 0.2)) {
            showWrongFlash = true
            shakeAnswer = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.showWrongFlash = false
            self?.shakeAnswer = false
        }
    }
}
