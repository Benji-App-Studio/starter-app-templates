import SwiftData
import SwiftUI

/// A short sitting: a set number of lines from the current topic, one at a time, read or spoken.
/// Finishing counts as today's practice.
struct PracticeView: View {
    @Environment(AppModel.self) private var model
    @Environment(FeedSettings.self) private var settings
    @Environment(Speaker.self) private var speaker
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \Favorite.createdAt, order: .reverse) private var favorites: [Favorite]
    @Query(sort: \OwnAffirmation.createdAt, order: .reverse) private var own: [OwnAffirmation]
    @Query private var customThemes: [CustomTheme]
    @Query private var days: [PracticeDay]

    @State private var lines: [FeedItem] = []
    @State private var index = 0
    @State private var finished = false

    private var theme: CardTheme { settings.themeChoice.theme(at: index, custom: customThemes) }
    private var progress: Double { lines.isEmpty ? 0 : Double(index + (finished ? 1 : 0)) / Double(lines.count) }

    var body: some View {
        ZStack {
            if finished {
                PracticeDoneView(count: lines.count, streak: Streaks.current(days), goals: model.profile.goals) { dismiss() }
                    .transition(.opacity)
            } else if lines.isEmpty {
                ContentUnavailableView {
                    Label("Nothing to practice", systemImage: "play.slash")
                } description: {
                    Text("This topic has no lines yet. Pick another topic in the feed.")
                } actions: {
                    Button("Close") { dismiss() }
                }
                .background(Theme.background)
            } else {
                session
            }
        }
        .animation(Motion.screen, value: finished)
        .onAppear(perform: load)
        .onDisappear { speaker.stop() }
        .sensoryFeedback(.success, trigger: finished) { _, new in new }
    }

    private var session: some View {
        ZStack {
            CardBackdrop(theme: theme)
                .ignoresSafeArea()
            CardText(text: lines[index].text, theme: theme)
                .padding(.horizontal, Theme.Spacing.section)
                .id(index)
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            VStack(spacing: Theme.Spacing.md) {
                HStack(spacing: Theme.Spacing.sm) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                        .labelStyle(.iconOnly)
                        .font(.body.weight(.medium))
                        .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                        .contentShape(.rect)
                    ProgressView(value: progress)
                        .tint(theme.textColor)
                        .animation(Motion.value, value: progress)
                    Text("\(index + 1)/\(lines.count)")
                        .font(Theme.Typeface.label)
                        .monospacedDigit()
                        .contentTransition(.numericText(value: Double(index)))
                }
                .foregroundStyle(theme.textColor)
                Spacer()
                Text("Say it out loud, slowly")
                    .font(Theme.Typeface.subheadline)
                    .foregroundStyle(theme.textColor.opacity(0.85))
                HStack(spacing: Theme.Spacing.sm) {
                    Button("Read aloud", systemImage: "speaker.wave.2") {
                        speaker.toggle(lines[index].text, voiceID: settings.state.voiceID)
                    }
                    .labelStyle(.iconOnly)
                    .font(.body.weight(.medium))
                    .foregroundStyle(theme.textColor)
                    .frame(width: Theme.Size.primaryButton, height: Theme.Size.primaryButton)
                    .contentShape(.rect)
                    .glassEffect(.regular.tint(theme.lightText ? .black.opacity(0.25) : .white.opacity(0.3)).interactive(), in: .circle)
                    PrimaryButton(title: index == lines.count - 1 ? "Finish" : "Next", action: next)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.xs)
            .buttonStyle(.plain)
        }
    }

    private func load() {
        let all = FeedBuilder.items(
            state: settings.state, profile: model.profile, entitled: model.entitled,
            favorites: favorites, own: own, day: settings.state.shuffleDay &+ 1
        )
        lines = Array(all.prefix(model.profile.practiceLength))
    }

    private func next() {
        speaker.stop()
        if index == lines.count - 1 {
            if settings.state.tracksStreak {
                Streaks.record(lines: max(lines.count, PracticeDay.linesForADay), in: context)
            }
            finished = true
        } else {
            withAnimation(Motion.screen) { index += 1 }
        }
    }
}
