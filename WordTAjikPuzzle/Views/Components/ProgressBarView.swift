//
//  ProgressBarView.swift
//  WordTAjikPuzzle
//
//  Slim animated progress bar used to show level progression.
//

import SwiftUI

struct ProgressBarView: View {
    let value: Double      // 0...1
    var height: CGFloat = 10

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Theme.cardFill(for: colorScheme))
                Capsule()
                    .fill(Theme.primaryGradient)
                    .frame(width: max(0, proxy.size.width * clampedValue))
                    .animation(.spring(response: 0.5, dampingFraction: 0.8),
                               value: clampedValue)
            }
        }
        .frame(height: height)
    }

    private var clampedValue: Double { min(max(value, 0), 1) }
}

#Preview {
    ProgressBarView(value: 0.4)
        .padding()
}
