//
//  LevelProvider.swift
//  WordTAjikPuzzle
//
//  Loads the 1000-level Tajik puzzle catalog from the bundled levels.json
//  resource at app launch and serves random-access lookup by id.
//

import Foundation

enum LevelProvider {
    /// All puzzle levels, ordered by id ascending. Lazily decoded once on
    /// first access.
    static let levels: [WordLevel] = loadFromBundle()

    static var count: Int { levels.count }

    /// O(1) lookup by id when the catalog is densely numbered 1...count, with
    /// a linear fallback in case the JSON ever ships gaps.
    static func level(id: Int) -> WordLevel? {
        guard !levels.isEmpty else { return nil }
        if id >= 1, id <= levels.count {
            let candidate = levels[id - 1]
            if candidate.id == id { return candidate }
        }
        return levels.first { $0.id == id }
    }

    /// Difficulty implied by a level id. Matches the tier ranges baked into
    /// the catalog so UI elements can colour locked levels appropriately.
    static func difficulty(forLevelID id: Int) -> Difficulty {
        switch id {
        case ...100:    return .easy
        case 101...400: return .medium
        case 401...800: return .hard
        default:        return .expert
        }
    }

    // MARK: - Loading

    private static func loadFromBundle() -> [WordLevel] {
        guard let url = Bundle.main.url(forResource: "levels", withExtension: "json") else {
            assertionFailure("levels.json missing from app bundle")
            return []
        }
        do {
            let data = try Data(contentsOf: url)
            let decoded = try JSONDecoder().decode([WordLevel].self, from: data)
            return decoded.sorted { $0.id < $1.id }
        } catch {
            assertionFailure("Failed to decode levels.json: \(error)")
            return []
        }
    }
}
