import SwiftUI

/// After a session: the time, the tries and, when most tries went right, an offer to mark the
/// command as mastered.
struct TrainingSummary: View {
    let command: Command
    let seconds: Int
    let successes: Int
    let attempts: Int
    @Binding var markMastered: Bool
    let onDone: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                Mascot(pose: .celebrate, size: Theme.Size.stepArt)
                // Fewer than half the tries right is still practice, but not a "nice session".
                Text(attempts > 0 && successes * 2 < attempts ? "Good try!" : "Nice session!")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                StatRow {
                    StatTile(value: Duration.seconds(seconds).formatted(.time(pattern: .minuteSecond)), label: "Trained")
                    StatTile(value: "\(successes)/\(attempts)", label: "Right tries")
                    StatTile(value: attempts > 0 ? "\(Int((Double(successes) / Double(attempts) * 100).rounded()))%" : "–", label: "Success")
                }
                Toggle(isOn: $markMastered) {
                    Label("Mark \(command.title) as mastered", systemImage: "checkmark.seal")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                }
                .tint(Theme.mint)
                .card()
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.lg)
        }
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "Done", action: onDone)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xs)
                .dynamicTypeSize(...Theme.denseTypeLimit)
        }
    }
}
