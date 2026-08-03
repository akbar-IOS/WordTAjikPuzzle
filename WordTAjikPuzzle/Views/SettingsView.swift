//
//  SettingsView.swift
//  WordTAjikPuzzle
//
//  Sound, music, haptics, reset, info, plus the achievements showcase.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var app: AppViewModel
    @Environment(\.colorScheme) private var colorScheme

    @State private var confirmReset = false

    var body: some View {
        ZStack {
            GradientBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    settingsSection(title: "Овоз") {
                        toggleRow(icon: "speaker.wave.2.fill",
                                  tint: Theme.primary,
                                  title: "Овоз",
                                  isOn: Binding(
                                    get: { app.progress.soundEnabled },
                                    set: { app.setSound(enabled: $0) }))
                        toggleRow(icon: "music.note",
                                  tint: Theme.secondary,
                                  title: "Мусиқӣ",
                                  isOn: Binding(
                                    get: { app.progress.musicEnabled },
                                    set: { app.setMusic(enabled: $0) }))
                        toggleRow(icon: "iphone.radiowaves.left.and.right",
                                  tint: Theme.accent,
                                  title: "Ларзиш",
                                  isOn: Binding(
                                    get: { app.progress.hapticsEnabled },
                                    set: { app.setHaptics(enabled: $0) }))
                    }

                    achievementsSection

                    settingsSection(title: "Маълумот") {
                        Button(role: .destructive) {
                            confirmReset = true
                        } label: {
                            HStack {
                                Image(systemName: "arrow.counterclockwise")
                                    .foregroundStyle(Theme.error)
                                Text("Аз нав оғоз кардан")
                                    .font(Theme.heading(15))
                                    .foregroundStyle(Theme.error)
                                Spacer()
                            }
                            .padding(14)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(Theme.cardFill(for: colorScheme)))
                        }
                        .buttonStyle(.plain)
                    }

                    settingsSection(title: "Дар бораи бозӣ") {
                        infoRow(title: "Версия", value: "1.0.0")
                        infoRow(title: "Сатҳҳои умумӣ", value: "\(app.totalLevels)")
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
        }
        .navigationTitle("Танзимот")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Пешрафтро пок кунем?", isPresented: $confirmReset) {
            Button("Бекор", role: .cancel) { }
            Button("Поксозӣ", role: .destructive) { app.resetProgress() }
        } message: {
            Text("Ҳамаи сатҳҳо, тангаҳо, холҳо ва мукофотҳо пок мешаванд.")
        }
    }

    // MARK: - Building blocks

    private func settingsSection<Content: View>(
        title: String,
        @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title.uppercased())
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundStyle(.secondary)
                .padding(.leading, 6)
            VStack(spacing: 1) {
                content()
            }
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Theme.cardFill(for: colorScheme))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(Theme.cardStroke(for: colorScheme), lineWidth: 1)))
        }
    }

    private func toggleRow(icon: String,
                           tint: Color,
                           title: String,
                           isOn: Binding<Bool>) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(tint)
                .frame(width: 28)
            Text(title).font(Theme.heading(15))
            Spacer()
            Toggle("", isOn: isOn)
                .labelsHidden()
                .tint(Theme.primary)
        }
        .padding(14)
    }

    private func infoRow(title: String, value: String) -> some View {
        HStack {
            Text(title).font(Theme.body(15))
            Spacer()
            Text(value).font(Theme.body(15)).foregroundStyle(.secondary)
        }
        .padding(14)
    }

    // MARK: - Achievements

    private var achievementsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("МУКОФОТҲО")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(app.unlockedAchievements.count)/\(Achievement.catalog.count)")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 6)

            VStack(spacing: 8) {
                ForEach(Achievement.catalog) { achievement in
                    achievementRow(achievement,
                                   unlocked: app.progress.unlockedAchievementIDs
                                                .contains(achievement.id))
                }
            }
        }
    }

    private func achievementRow(_ achievement: Achievement,
                                unlocked: Bool) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(unlocked ? AnyShapeStyle(Theme.primaryGradient)
                                   : AnyShapeStyle(Color.gray.opacity(0.3)))
                    .frame(width: 44, height: 44)
                Image(systemName: achievement.iconName)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(unlocked ? .white : .secondary)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(achievement.title)
                    .font(Theme.heading(15))
                    .foregroundStyle(unlocked ? .primary : .secondary)
                Text(achievement.detail)
                    .font(Theme.body(13))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: unlocked ? "checkmark.seal.fill" : "lock.fill")
                .foregroundStyle(unlocked ? Theme.success : .gray)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Theme.cardFill(for: colorScheme))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Theme.cardStroke(for: colorScheme), lineWidth: 1)))
    }
}

#Preview {
    NavigationStack {
        SettingsView().environmentObject(AppViewModel())
    }
}
