//
//  GameView.swift
//  WordTAjikPuzzle
//
//  The puzzle screen: pills + answer slots + scrambled pool + actions,
//  with confetti and a Level Complete overlay.
//

import SwiftUI

/// Outer view: spins up a GameViewModel bound to the env AppViewModel.
struct GameView: View {
    @EnvironmentObject private var app: AppViewModel
    @State private var game: GameViewModel?

    var body: some View {
        Group {
            if let game {
                GameContentView(game: game).environmentObject(app)
            } else {
                ZStack { GradientBackground(); ProgressView() }
            }
        }
        .task {
            guard game == nil else { return }
            let id = max(1, min(app.progress.currentLevel, LevelProvider.count))
            let level = LevelProvider.level(id: id) ?? LevelProvider.levels[0]
            game = GameViewModel(app: app, level: level)
        }
    }
}

/// Inner view: assumes a valid GameViewModel is present.
private struct GameContentView: View {
    @ObservedObject var game: GameViewModel
    @EnvironmentObject private var app: AppViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack {
            GradientBackground()

            VStack(spacing: 18) {
                topBar
                statsRow
                progressSection

                Spacer(minLength: 8)

                answerSlots
                    .modifier(ShakeEffect(animatableData: game.shakeAnswer ? 1 : 0))

                if let message = game.statusMessage {
                    Text(message)
                        .font(Theme.body(14))
                        .foregroundStyle(game.showWrongFlash ? Theme.error : .secondary)
                        .transition(.opacity)
                }

                Spacer(minLength: 8)

                scrambledPool
                actionButtons
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 16)

            ConfettiView(isActive: game.showConfetti)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            if game.showLevelComplete {
                levelCompleteOverlay
                    .transition(.scale.combined(with: .opacity))
            }

            if let achievement = app.newlyUnlockedAchievement {
                achievementToast(achievement)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .navigationBarBackButtonHidden(true)
    }

    // MARK: - Top bar

    private var topBar: some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.primary)
                    .padding(10)
                    .background(Circle().fill(Theme.cardFill(for: colorScheme)))
            }
            Spacer()
            VStack(spacing: 2) {
                Text("Сатҳ \(game.level.id)")
                    .font(Theme.heading(18))
                    .foregroundStyle(.primary)
                Text(game.level.difficulty.localizedLabel.uppercased())
                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Capsule().fill(tierGradient(for: game.level.difficulty)))
            }
            Spacer()
            Color.clear.frame(width: 40, height: 40)
        }
    }

    private func tierGradient(for difficulty: Difficulty) -> LinearGradient {
        switch difficulty {
        case .easy:   return Theme.successGradient
        case .medium: return Theme.primaryGradient
        case .hard:   return Theme.coinGradient
        case .expert: return LinearGradient(
            colors: [Theme.error, Theme.secondary],
            startPoint: .topLeading,
            endPoint: .bottomTrailing)
        }
    }

    private var statsRow: some View {
        HStack(spacing: 10) {
            StatPill(icon: "number.square.fill",
                     title: "Сатҳ",
                     value: "\(game.level.id) / \(LevelProvider.count)",
                     tint: Theme.primary)
            StatPill(icon: "trophy.fill",
                     title: "Холҳо",
                     value: "\(app.progress.score)",
                     tint: Theme.accent)
            StatPill(icon: "circle.hexagongrid.fill",
                     title: "Тангаҳо",
                     value: "\(app.progress.coins)",
                     tint: Theme.secondary)
        }
    }

    private var progressSection: some View {
        ProgressBarView(value: game.overallProgress)
    }

    // MARK: - Answer slots

    private var answerSlots: some View {
        let tileSize = computeTileSize(for: game.answerTiles.count)
        return WrapLayout(spacing: 8) {
            ForEach(Array(game.answerTiles.enumerated()), id: \.offset) { idx, tile in
                Button {
                    game.tapAnswerTile(at: idx)
                } label: {
                    LetterTile(letter: tile?.letter ?? "",
                               state: tileState(for: idx, tile: tile),
                               size: tileSize)
                }
                .buttonStyle(.plain)
                .disabled(tile == nil)
            }
        }
    }

    private func tileState(for slotIndex: Int,
                           tile: GameViewModel.TileItem?) -> LetterTile.TileState {
        if tile == nil { return .empty }
        if game.showCorrectFlash { return .correct }
        if game.showWrongFlash   { return .wrong }
        if game.revealedHintIndices.contains(slotIndex) { return .correct }
        return .normal
    }

    // MARK: - Pool

    private var scrambledPool: some View {
        let tileSize = computeTileSize(for: game.poolTiles.count)
        return WrapLayout(spacing: 8) {
            ForEach(Array(game.poolTiles.enumerated()), id: \.offset) { idx, tile in
                Group {
                    if let tile {
                        Button {
                            game.tapPoolTile(at: idx)
                        } label: {
                            LetterTile(letter: tile.letter,
                                       state: .normal,
                                       size: tileSize)
                        }
                        .buttonStyle(.plain)
                    } else {
                        Color.clear.frame(width: tileSize, height: tileSize)
                    }
                }
            }
        }
    }

    private func computeTileSize(for count: Int) -> CGFloat {
        switch count {
        case 0...6:   return 56
        case 7:       return 50
        case 8...9:   return 44
        case 10...11: return 40
        case 12...13: return 36
        case 14...15: return 32
        case 16...17: return 30
        default:      return 28
        }
    }

    // MARK: - Action buttons

    private var actionButtons: some View {
        VStack(spacing: 10) {
            PrimaryButton(title: "Санҷиш",
                          systemImage: "checkmark.seal.fill",
                          gradient: Theme.successGradient) {
                game.checkAnswer()
            }
            .opacity(game.allSlotsFilled ? 1.0 : 0.6)

            HStack(spacing: 10) {
                SecondaryButton(title: "Кӯмак (\(GameConstants.hintCoinCost))",
                                systemImage: "lightbulb.fill") {
                    _ = game.useHint()
                }
                SecondaryButton(title: "Омехта",
                                systemImage: "shuffle") {
                    game.shuffle()
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - Level complete overlay

    private var levelCompleteOverlay: some View {
        ZStack {
            Color.black.opacity(0.35).ignoresSafeArea()
            VStack(spacing: 18) {
                ZStack {
                    Circle()
                        .fill(Theme.successGradient)
                        .frame(width: 92, height: 92)
                    Image(systemName: "checkmark")
                        .font(.system(size: 44, weight: .black))
                        .foregroundStyle(.white)
                }
                Text("Офарин!")
                    .font(Theme.title(28))
                Text(game.level.word)
                    .font(Theme.heading(22))
                    .foregroundStyle(Theme.primary)

                HStack(spacing: 18) {
                    rewardChip(icon: "trophy.fill",
                               value: "+\(game.level.difficulty.pointsReward)",
                               tint: Theme.accent)
                    rewardChip(icon: "circle.hexagongrid.fill",
                               value: "+\(game.level.difficulty.coinReward)",
                               tint: Theme.secondary)
                }
                .padding(.top, 4)

                VStack(spacing: 10) {
                    if game.level.id < LevelProvider.count {
                        PrimaryButton(title: "Давом додан",
                                      systemImage: "arrow.right.circle.fill") {
                            _ = game.goToNextLevel()
                        }
                    } else {
                        Text("Шумо ҳамаи сатҳҳоро ба итмом расондед!")
                            .font(Theme.heading(15))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(Theme.success)
                    }
                    SecondaryButton(title: "Бозгашт",
                                    systemImage: "house.fill") {
                        dismiss()
                    }
                    .frame(maxWidth: .infinity)
                }
                .padding(.top, 6)
            }
            .padding(24)
            .frame(maxWidth: 340)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(colorScheme == .dark
                          ? Color(red: 0.13, green: 0.13, blue: 0.20)
                          : Color.white)
                    .shadow(radius: 30))
            .padding(.horizontal, 24)
        }
    }

    private func rewardChip(icon: String, value: String, tint: Color) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon).foregroundStyle(tint)
            Text(value).font(Theme.heading(16))
        }
        .padding(.horizontal, 14).padding(.vertical, 8)
        .background(Capsule().fill(tint.opacity(0.15)))
    }

    // MARK: - Achievement toast

    private func achievementToast(_ achievement: Achievement) -> some View {
        VStack {
            HStack(spacing: 12) {
                Image(systemName: achievement.iconName)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(10)
                    .background(Circle().fill(Theme.primaryGradient))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Мукофот!")
                        .font(Theme.body(12))
                        .foregroundStyle(.secondary)
                    Text(achievement.title)
                        .font(Theme.heading(16))
                }
                Spacer()
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Theme.cardFill(for: colorScheme))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Theme.accent.opacity(0.5), lineWidth: 1.5))
                    .shadow(radius: 12))
            .padding(.horizontal, 20)
            .padding(.top, 8)
            Spacer()
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.4) {
                withAnimation { app.newlyUnlockedAchievement = nil }
            }
        }
    }
}

// MARK: - Helpers

/// Layout that wraps subviews onto new rows when out of width.
struct WrapLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize,
                      subviews: Subviews,
                      cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var rowWidth: CGFloat = 0
        var rowHeight: CGFloat = 0
        var totalHeight: CGFloat = 0
        var widestRow: CGFloat = 0

        for sub in subviews {
            let size = sub.sizeThatFits(.unspecified)
            if rowWidth + size.width > maxWidth {
                totalHeight += rowHeight + spacing
                widestRow = max(widestRow, rowWidth - spacing)
                rowWidth = 0
                rowHeight = 0
            }
            rowWidth += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        totalHeight += rowHeight
        widestRow = max(widestRow, rowWidth - spacing)
        return CGSize(width: maxWidth.isFinite ? maxWidth : widestRow,
                      height: totalHeight)
    }

    func placeSubviews(in bounds: CGRect,
                       proposal: ProposedViewSize,
                       subviews: Subviews,
                       cache: inout ()) {
        let maxWidth = bounds.width
        var rows: [[(index: Int, size: CGSize)]] = [[]]
        var rowWidth: CGFloat = 0
        var rowHeight: CGFloat = 0
        var rowHeights: [CGFloat] = [0]

        for (i, sub) in subviews.enumerated() {
            let size = sub.sizeThatFits(.unspecified)
            if rowWidth + size.width > maxWidth, !rows[rows.count - 1].isEmpty {
                rows.append([])
                rowHeights.append(0)
                rowWidth = 0
                rowHeight = 0
            }
            rows[rows.count - 1].append((i, size))
            rowWidth += size.width + spacing
            rowHeight = max(rowHeight, size.height)
            rowHeights[rowHeights.count - 1] = rowHeight
        }

        var y = bounds.minY
        for (rowIdx, row) in rows.enumerated() {
            let rowWidthTotal = row.reduce(CGFloat(0)) { $0 + $1.size.width } +
                spacing * CGFloat(max(0, row.count - 1))
            var x = bounds.minX + (maxWidth - rowWidthTotal) / 2
            for entry in row {
                subviews[entry.index].place(
                    at: CGPoint(x: x, y: y),
                    anchor: .topLeading,
                    proposal: ProposedViewSize(entry.size))
                x += entry.size.width + spacing
            }
            y += rowHeights[rowIdx] + spacing
        }
    }
}

/// Wrong-answer shake.
struct ShakeEffect: GeometryEffect {
    var animatableData: CGFloat
    func effectValue(size: CGSize) -> ProjectionTransform {
        let amount = sin(animatableData * .pi * 4) * 8
        return ProjectionTransform(CGAffineTransform(translationX: amount, y: 0))
    }
}
