import SwiftData
import SwiftUI

/// A command's page: level, length and equipment, the dog's statistics on it, Start, and "My dog
/// knows this command".
struct CommandView: View {
    let commandID: String

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Query private var mastered: [MasteredCommand]
    @Query(sort: \TrainingSession.date, order: .reverse) private var sessions: [TrainingSession]
    @State private var training = false
    @State private var changes = 0
    @State private var knows = false

    private var command: Command? { Library.command(commandID) }
    private var isMastered: Bool { mastered.contains { $0.commandID == commandID } }
    private var mine: [TrainingSession] { sessions.filter { $0.commandID == commandID } }

    private var successRate: Int? {
        let attempts = mine.reduce(0) { $0 + $1.attempts }
        guard attempts > 0 else { return nil }
        return Int((Double(mine.reduce(0) { $0 + $1.successes }) / Double(attempts) * 100).rounded())
    }

    private var secondsTrained: Int { mine.reduce(0) { $0 + $1.seconds } }

    var body: some View {
        if let command {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    ArtTile(pose: command.pose, fill: isMastered ? Theme.mintSoft : Theme.accentSoft, size: Theme.Size.heroArt)
                        .frame(maxWidth: .infinity)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Text(command.title)
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                        Text(command.summary)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.muted)
                    }
                    facts(command)
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        Text("Command statistics")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                        StatRow {
                            StatTile(value: successRate.map { "\($0)%" } ?? "–", label: "Success rate")
                            StatTile(value: WalkFormat.duration(secondsTrained), label: "Time trained")
                            StatTile(value: "\(mine.count)", label: mine.count == 1 ? "Session" : "Sessions")
                        }
                        Text("Most dogs need several short sessions. Stop while it's still fun.")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                    }
                    Toggle(isOn: $knows) {
                        Label("My dog knows this command", systemImage: "checkmark.seal")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                    }
                    .tint(Theme.mint)
                    .card()
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
            }
            .scrollIndicators(.hidden)
            .background(Theme.background)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                PrimaryButton(title: "Start training", symbol: model.entitled ? nil : "lock.fill") {
                    if model.entitled { training = true } else { model.presentPaywall() }
                }
                .accessibilityHint(model.entitled ? "" : "Included with a subscription")
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.xs)
                .background(Theme.background)
                .dynamicTypeSize(...Theme.denseTypeLimit)
            }
            .navigationTitle(command.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { FavoriteButton(id: command.id) }
            }
            .fullScreenCover(isPresented: $training) { TrainerView(command: command) }
            .sensoryFeedback(.success, trigger: changes)
            .onAppear { knows = isMastered }
            .onChange(of: isMastered) { _, value in knows = value }
            .onChange(of: knows) { _, value in if value != isMastered { setMastered(value) } }
        }
    }

    private func facts(_ command: Command) -> some View {
        StatRow {
            StatTile(value: command.levelTitle, label: "Level")
            StatTile(value: "\(command.minutes) min", label: "Length")
            StatTile(value: command.equipment.joined(separator: ", "), label: "Equipment")
        }
    }

    private func setMastered(_ on: Bool) {
        if on {
            context.insert(MasteredCommand(commandID: commandID))
            changes += 1
        } else {
            for record in mastered where record.commandID == commandID { context.delete(record) }
        }
    }
}
