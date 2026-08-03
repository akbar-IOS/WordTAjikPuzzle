//
//  GradientBackground.swift
//  WordTAjikPuzzle
//
//  Full-screen brand backdrop with soft floating blobs for visual depth.
//

import SwiftUI

struct GradientBackground: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack {
            Theme.backgroundGradient(for: colorScheme)
                .ignoresSafeArea()

            // Decorative floating blobs — purely cosmetic.
            Circle()
                .fill(Theme.primary.opacity(0.18))
                .frame(width: 280, height: 280)
                .blur(radius: 60)
                .offset(x: -120, y: -260)

            Circle()
                .fill(Theme.secondary.opacity(0.16))
                .frame(width: 260, height: 260)
                .blur(radius: 80)
                .offset(x: 130, y: 320)
        }
        .allowsHitTesting(false)
    }
}

#Preview {
    GradientBackground()
}
