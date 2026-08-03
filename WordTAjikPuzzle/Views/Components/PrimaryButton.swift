//
//  PrimaryButton.swift
//  WordTAjikPuzzle
//
//  Reusable big-action button used across the menu and game screens.
//

import SwiftUI

struct PrimaryButton: View {
    let title: String
    let systemImage: String?
    let gradient: LinearGradient
    let action: () -> Void

    @State private var pressed = false

    init(title: String,
         systemImage: String? = nil,
         gradient: LinearGradient = Theme.primaryGradient,
         action: @escaping () -> Void) {
        self.title = title
        self.systemImage = systemImage
        self.gradient = gradient
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: 18, weight: .bold))
                }
                Text(title)
                    .font(Theme.heading(18))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(gradient)
                    .shadow(color: Theme.primary.opacity(0.35),
                            radius: 12, x: 0, y: 6))
        }
        .buttonStyle(.plain)
        .scaleEffect(pressed ? 0.97 : 1.0)
        .animation(.spring(response: 0.25, dampingFraction: 0.7), value: pressed)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in pressed = true }
                .onEnded { _ in pressed = false })
    }
}

/// Compact secondary button — for tertiary actions on the game screen.
struct SecondaryButton: View {
    let title: String
    let systemImage: String
    let action: () -> Void

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: systemImage)
                    .font(.system(size: 16, weight: .bold))
                Text(title)
                    .font(Theme.body(15))
            }
            .foregroundStyle(.primary)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                Capsule()
                    .fill(Theme.cardFill(for: colorScheme))
                    .overlay(
                        Capsule().stroke(Theme.cardStroke(for: colorScheme),
                                         lineWidth: 1)))
        }
        .buttonStyle(.plain)
    }
}
