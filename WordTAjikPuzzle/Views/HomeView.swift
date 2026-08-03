//
//  HomeView.swift
//  WordTAjikPuzzle
//
//  Main menu: branded logo, persistent progress summary, and the two primary
//  entry points (Continue Game / Settings).
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var app: AppViewModel

    @State private var showGame = false
    @State private var showSettings = false
    @State private var logoBounce = false
    @State private var logoSpin = false

    var body: some View {
        NavigationStack {
            ZStack {
                GradientBackground()

                VStack(spacing: 24) {
                    Spacer()

                    logoSection

                    Spacer()

                    progressCard

                    VStack(spacing: 14) {
                        PrimaryButton(title: continueButtonTitle,
                                      systemImage: "play.fill") {
                            showGame = true
                        }
                        PrimaryButton(title: "Танзимот",
                                      systemImage: "gearshape.fill",
                                      gradient: Theme.coinGradient) {
                            showSettings = true
                        }
                    }
                    .padding(.horizontal, 22)
                    .padding(.bottom, 32)
                }
            }
            .navigationDestination(isPresented: $showGame) {
                GameView().environmentObject(app)
            }
            .navigationDestination(isPresented: $showSettings) {
                SettingsView().environmentObject(app)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.5)
                .repeatForever(autoreverses: true)) {
                logoBounce.toggle()
            }
            withAnimation(.easeInOut(duration: 6.0).repeatForever(autoreverses: false)) {
                logoSpin = true
            }
        }
    }

    // MARK: - Derived

    private var hasStarted: Bool {
        !app.progress.completedLevelIDs.isEmpty
    }

    private var continueButtonTitle: String {
        hasStarted ? "Идома додан" : "Оғози Бозӣ"
    }

    // MARK: - Logo

    private var logoSection: some View {
        VStack(spacing: 18) {
            ZStack {
                // Soft glow halo behind the logo.
                Circle()
                    .fill(Theme.primary.opacity(0.25))
                    .frame(width: 220, height: 220)
                    .blur(radius: 32)

                // Rotating ring for visual interest.
                Circle()
                    .strokeBorder(Theme.primaryGradient, lineWidth: 4)
                    .frame(width: 170, height: 170)
                    .rotationEffect(.degrees(logoSpin ? 360 : 0))

                Circle()
                    .fill(Theme.primaryGradient)
                    .frame(width: 130, height: 130)
                    .shadow(color: Theme.primary.opacity(0.5),
                            radius: 22, x: 0, y: 10)

                Image(systemName: "textformat.abc")
                    .font(.system(size: 60, weight: .black))
                    .foregroundStyle(.white)
            }
            .scaleEffect(logoBounce ? 1.04 : 0.98)

            VStack(spacing: 6) {
                Text("Калимабозӣ")
                    .font(Theme.title(40))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Theme.primaryGradient)
            }
        }
    }

    // MARK: - Progress card

    private var progressCard: some View {
        let solved = app.progress.completedLevelIDs.count
        let total = app.totalLevels
        let currentLevel = max(1, min(app.progress.currentLevel, total))
        let tier = LevelProvider.difficulty(forLevelID: currentLevel).localizedLabel

        return VStack(spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("Сатҳи ҷорӣ")
                    .font(Theme.body(13))
                    .foregroundStyle(.secondary)
                Spacer()
                Text(tier)
                    .font(Theme.body(12))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(Theme.primaryGradient))
            }

            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("\(solved)")
                    .font(Theme.title(38))
                    .foregroundStyle(Theme.primaryGradient)
                Text("/ \(total)")
                    .font(Theme.heading(20))
                    .foregroundStyle(.secondary)
                Spacer()
                miniStat(icon: "circle.hexagongrid.fill",
                         value: "\(app.progress.coins)",
                         tint: Theme.secondary)
                miniStat(icon: "trophy.fill",
                         value: "\(app.progress.score)",
                         tint: Theme.accent)
            }

            ProgressBarView(value: Double(solved) / Double(max(1, total)))
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(Color.white.opacity(0.15), lineWidth: 1)))
        .padding(.horizontal, 22)
    }

    private func miniStat(icon: String, value: String, tint: Color) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon).foregroundStyle(tint)
            Text(value).font(Theme.heading(14))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Capsule().fill(tint.opacity(0.15)))
    }
}

#Preview {
    HomeView().environmentObject(AppViewModel())
}
