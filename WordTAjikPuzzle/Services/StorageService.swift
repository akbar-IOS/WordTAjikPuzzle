//
//  StorageService.swift
//  WordTAjikPuzzle
//
//  Wraps UserDefaults persistence of PlayerProgress as JSON. Keeping it in one
//  place keeps the ViewModel free of encoding boilerplate and lets tests swap
//  it for an in-memory implementation if needed.
//

import Foundation

protocol StorageServicing {
    func load() -> PlayerProgress
    func save(_ progress: PlayerProgress)
    func clear()
}

final class StorageService: StorageServicing {
    private let defaults: UserDefaults
    private let key = "wordTajikPuzzle.playerProgress.v1"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> PlayerProgress {
        guard let data = defaults.data(forKey: key) else { return .initial }
        do {
            return try JSONDecoder().decode(PlayerProgress.self, from: data)
        } catch {
            // Corrupted or incompatible payload — fall back to a fresh state.
            return .initial
        }
    }

    func save(_ progress: PlayerProgress) {
        do {
            let data = try JSONEncoder().encode(progress)
            defaults.set(data, forKey: key)
        } catch {
            // Best-effort save; swallowing here is acceptable for a single-key
            // local cache and keeps the call site free of try/catch noise.
        }
    }

    func clear() {
        defaults.removeObject(forKey: key)
    }
}
