//
//  HapticService.swift
//  WordTAjikPuzzle
//
//  Thin wrapper over UIFeedbackGenerator. Centralizing this lets the user's
//  haptics-enabled preference be honoured from a single place.
//

import UIKit

enum HapticStyle {
    case light
    case medium
    case heavy
    case success
    case warning
    case error
    case selection
}

protocol HapticServicing: AnyObject {
    func fire(_ style: HapticStyle)
    var isEnabled: Bool { get set }
}

final class HapticService: HapticServicing {
    var isEnabled: Bool = true

    func fire(_ style: HapticStyle) {
        guard isEnabled else { return }
        switch style {
        case .light:
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        case .medium:
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        case .heavy:
            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
        case .success:
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        case .warning:
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
        case .error:
            UINotificationFeedbackGenerator().notificationOccurred(.error)
        case .selection:
            UISelectionFeedbackGenerator().selectionChanged()
        }
    }
}
