//
//  LetterTile.swift
//  WordTAjikPuzzle
//
//  A draggable/tappable letter tile used in the scrambled letter row and as
//  the visual unit of an answer slot.
//

import SwiftUI

struct LetterTile: View {
    let letter: String
    var state: TileState = .normal
    var size: CGFloat = 56

    enum TileState {
        case normal     // available in the scrambled pool
        case used       // dimmed (already placed)
        case correct    // green flash on success
        case wrong      // red flash on failure
        case empty      // placeholder slot
    }

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        Text(letter)
            .font(Theme.tile(size * 0.5))
            .foregroundStyle(foreground)
            .frame(width: size, height: size)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(background))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(stroke, lineWidth: state == .empty ? 1.5 : 0)
                    .opacity(state == .empty ? 1 : 0))
            .shadow(color: shadowColor, radius: 6, x: 0, y: 3)
            .opacity(state == .used ? 0.25 : 1.0)
            .scaleEffect(state == .correct ? 1.08 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: state)
    }

    private var background: AnyShapeStyle {
        switch state {
        case .normal, .used:
            return AnyShapeStyle(Theme.primaryGradient)
        case .correct:
            return AnyShapeStyle(Theme.successGradient)
        case .wrong:
            return AnyShapeStyle(LinearGradient(
                colors: [Theme.error, Color(red: 1.0, green: 0.45, blue: 0.45)],
                startPoint: .topLeading, endPoint: .bottomTrailing))
        case .empty:
            return AnyShapeStyle(Color.clear)
        }
    }

    private var foreground: Color {
        switch state {
        case .empty: return .secondary
        default: return .white
        }
    }

    private var stroke: Color {
        colorScheme == .dark ? Color.white.opacity(0.3) : Color.black.opacity(0.18)
    }

    private var shadowColor: Color {
        switch state {
        case .empty: return .clear
        case .wrong: return Theme.error.opacity(0.4)
        case .correct: return Theme.success.opacity(0.4)
        default: return Theme.primary.opacity(0.3)
        }
    }
}

#Preview {
    HStack {
        LetterTile(letter: "Ӯ", state: .normal)
        LetterTile(letter: "Ҷ", state: .correct)
        LetterTile(letter: "Х", state: .wrong)
        LetterTile(letter: "", state: .empty)
    }
    .padding()
}
