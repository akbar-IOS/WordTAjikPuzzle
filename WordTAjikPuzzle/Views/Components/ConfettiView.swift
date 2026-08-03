//
//  ConfettiView.swift
//  WordTAjikPuzzle
//
//  Pure-SwiftUI confetti burst — no third-party deps. Emits a fixed number of
//  pieces that fall and rotate, then fade out. The parent toggles `isActive`
//  to trigger a fresh burst.
//

import SwiftUI

struct ConfettiView: View {
    let isActive: Bool
    var pieceCount: Int = 70

    @State private var pieces: [ConfettiPiece] = []

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                ForEach(pieces) { piece in
                    ConfettiShape(piece: piece, screenSize: proxy.size)
                }
            }
            .onChange(of: isActive) { _, active in
                if active { burst() }
            }
            .onAppear { if isActive { burst() } }
        }
        .allowsHitTesting(false)
    }

    private func burst() {
        pieces = (0..<pieceCount).map { _ in ConfettiPiece.random() }
    }
}

/// Internal model describing a single confetti piece's randomized animation.
struct ConfettiPiece: Identifiable {
    let id = UUID()
    let xStart: CGFloat        // 0...1, relative to width
    let xDrift: CGFloat        // -1...1, horizontal sway as it falls
    let color: Color
    let rotation: Double       // final rotation in degrees
    let duration: Double
    let delay: Double
    let size: CGFloat
    let shape: Shape

    enum Shape: CaseIterable { case circle, rectangle, triangle }

    static func random() -> ConfettiPiece {
        let palette: [Color] = [
            Theme.primary, Theme.secondary, Theme.accent,
            Theme.success, .pink, .purple, .blue, .orange
        ]
        return ConfettiPiece(
            xStart: .random(in: 0...1),
            xDrift: .random(in: -0.3...0.3),
            color: palette.randomElement() ?? Theme.primary,
            rotation: .random(in: 180...720),
            duration: .random(in: 1.6...2.6),
            delay: .random(in: 0...0.4),
            size: .random(in: 8...14),
            shape: Shape.allCases.randomElement() ?? .rectangle)
    }
}

private struct ConfettiShape: View {
    let piece: ConfettiPiece
    let screenSize: CGSize

    @State private var animate = false

    var body: some View {
        Group {
            switch piece.shape {
            case .circle:
                Circle().fill(piece.color)
            case .rectangle:
                RoundedRectangle(cornerRadius: 2).fill(piece.color)
            case .triangle:
                TrianglePath().fill(piece.color)
            }
        }
        .frame(width: piece.size, height: piece.size)
        .rotationEffect(.degrees(animate ? piece.rotation : 0))
        .position(
            x: screenSize.width * (piece.xStart + (animate ? piece.xDrift : 0)),
            y: animate ? screenSize.height + 40 : -40)
        .opacity(animate ? 0 : 1)
        .onAppear {
            withAnimation(.easeOut(duration: piece.duration).delay(piece.delay)) {
                animate = true
            }
        }
    }
}

private struct TrianglePath: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
