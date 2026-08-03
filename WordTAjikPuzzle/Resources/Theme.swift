//
//  Theme.swift
//  WordTAjikPuzzle
//
//  Centralized colors, gradients, typography, and tunable game constants.
//  Adapts to Light/Dark mode via SwiftUI's environment.
//

import SwiftUI

enum Theme {

    // MARK: - Brand colors

    /// Primary brand tint (deep indigo). Defined inline so the project doesn't
    /// rely on Asset Catalog entries that aren't present.
    static let primary = Color(red: 0.36, green: 0.40, blue: 0.95)
    static let secondary = Color(red: 0.95, green: 0.38, blue: 0.65)
    static let accent = Color(red: 1.00, green: 0.78, blue: 0.30)

    static let success = Color(red: 0.20, green: 0.75, blue: 0.45)
    static let error = Color(red: 0.95, green: 0.35, blue: 0.35)

    // MARK: - Backgrounds

    /// Full-screen background gradient that subtly shifts between Light and
    /// Dark mode.
    static func backgroundGradient(for scheme: ColorScheme) -> LinearGradient {
        switch scheme {
        case .dark:
            return LinearGradient(
                colors: [
                    Color(red: 0.08, green: 0.09, blue: 0.20),
                    Color(red: 0.15, green: 0.08, blue: 0.28),
                    Color(red: 0.05, green: 0.05, blue: 0.15)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing)
        default:
            return LinearGradient(
                colors: [
                    Color(red: 0.93, green: 0.95, blue: 1.00),
                    Color(red: 0.98, green: 0.90, blue: 0.96),
                    Color(red: 0.88, green: 0.95, blue: 0.98)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing)
        }
    }

    static let primaryGradient = LinearGradient(
        colors: [primary, secondary],
        startPoint: .topLeading,
        endPoint: .bottomTrailing)

    static let successGradient = LinearGradient(
        colors: [success, Color(red: 0.30, green: 0.85, blue: 0.55)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing)

    static let coinGradient = LinearGradient(
        colors: [accent, Color(red: 1.0, green: 0.55, blue: 0.15)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing)

    // MARK: - Card style

    /// Adaptive card fill, with a touch of translucency over backgrounds.
    static func cardFill(for scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color.white.opacity(0.08)
            : Color.white.opacity(0.85)
    }

    static func cardStroke(for scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color.white.opacity(0.12)
            : Color.black.opacity(0.06)
    }

    // MARK: - Typography

    static func title(_ size: CGFloat = 34) -> Font {
        .system(size: size, weight: .heavy, design: .rounded)
    }

    static func heading(_ size: CGFloat = 22) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }

    static func body(_ size: CGFloat = 17) -> Font {
        .system(size: size, weight: .medium, design: .rounded)
    }

    static func tile(_ size: CGFloat = 28) -> Font {
        .system(size: size, weight: .black, design: .rounded)
    }
}

// MARK: - Game constants

enum GameConstants {
    static let hintCoinCost = 3
}
