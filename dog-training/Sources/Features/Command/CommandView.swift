import SwiftData
import SwiftUI

/// A command's page: Biscuit doing it, level, length and equipment, the dog's own numbers on it, Start,
/// and "My dog knows this command".
struct CommandView: View {
    let commandID: String

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Query private var mastered: [MasteredCommand]
    @Query(sort: \TrainingSession.date, order: .reverse) private var sessions: [TrainingSession]
    @State private var training = false
    @State private var changes = 0

    private var command: Command? { Library.command(commandID) }
    private var isMastered: Bool { mastered.contains { $0.commandID == commandID } }
    private var mine: [TrainingSession] { sessions.filter { $0.commandID == commandID } }
    private var successRate: Int? {
        let attempts = mine.reduce(0) { $0 + $1.attempts }
        guard attempts > 0 else { return nil }
        return Int((Double(mine.reduce(0) { $0 + $1.successes }) / Double(attempts) * 100).rounded())
    }

    var body: some View {
        if let command {
            SceneSheet(pose: command.pose) {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Text(command.title)
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                        Text(command.summary)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.muted)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    facts(command)
                    numbers
                    Toggle(isOn: mastery) {
                        Label("My dog knows this command", systemImage: isMastered ? "checkmark.seal.fill" : "checkmark.seal")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                            .contentTransition(.symbolEffect(.replace))
                    }
                    .tint(Theme.mint)
                    .card()
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                SceneFootBar {
                    PrimaryButton(title: "Start training", symbol: model.entitled ? nil : "lock.fill") {
                        if model.entitled { training = true } else { model.presentPaywall() }
                    }
                    .accessibilityHint(model.entitled ? "" : "Included with a subscription")
                }
            }
            .scenePageBar(title: command.title, favoriteID: command.id)
            .fullScreenCover(isPresented: $training) { TrainerView(command: command, isMastered: isMastered) }
            .sensoryFeedback(.success, trigger: changes)
        }
    }

    /// Level, length and equipment in one card.
    private func facts(_ command: Command) -> some View {
        VStack(spacing: 0) {
            ValueLine(title: "Level") {
                LevelBars(level: command.level)
                Text(command.levelTitle)
            }
            Divider().overlay(Theme.hairline)
            ValueLine(title: "Length") { Text("\(command.minutes) min") }
            Divider().overlay(Theme.hairline)
            ValueLine(title: "You need") { Text(command.equipment.joined(separator: ", ")) }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
    }

    @ViewBuilder private var numbers: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("\(model.dog.name)'s practice")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            if mine.isEmpty {
                Text("No sessions yet. Most dogs need several short ones: stop while it's still fun.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                StatRow {
                    StatTile(value: successRate.map { "\($0)%" } ?? "–", label: "Went right")
                    StatTile(value: WalkFormat.duration(mine.reduce(0) { $0 + $1.seconds }), label: "Trained")
                    StatTile(value: "\(mine.count)", label: mine.count == 1 ? "Session" : "Sessions")
                }
            }
        }
    }

    private var mastery: Binding<Bool> { Binding { isMastered } set: { setMastered($0) } }

    private func setMastered(_ on: Bool) {
        withAnimation(Motion.quick) { context.setMastered(commandID, on) }
        if on { changes += 1 }
    }
}
