import SwiftUI

/// After a session: the time, the tries and, when the command is not on the list yet, an offer to mark it
/// as mastered.
struct TrainingSummary: View {
    let command: Command
    let seconds: Int
    let successes: Int
    let attempts: Int
    let isMastered: Bool
    @Binding var markMastered: Bool

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                // Fewer than half the tries right is still practice, but not a "nice session".
                Text(attempts > 0 && successes * 2 < attempts ? "Good try!" : "Nice session!")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                    .comesIn(0)
                StatRow {
                    StatTile(value: Duration.seconds(seconds).formatted(.time(pattern: .minuteSecond)), label: "Trained")
                    StatTile(value: "\(successes)/\(attempts)", label: "Tries right")
                    StatTile(value: attempts > 0 ? "\(Int((Double(successes) / Double(attempts) * 100).rounded()))%" : "–", label: "Success")
                }
                .comesIn(1)
                if isMastered {
                    Label("\(command.title) is on the mastered list", systemImage: "checkmark.seal.fill")
                        .font(Theme.Typeface.callout.weight(.medium))
                        .foregroundStyle(Theme.mint)
                        .comesIn(2)
                } else {
                    Toggle(isOn: $markMastered) {
                        Label("Mark \(command.title) as mastered", systemImage: "checkmark.seal")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                    }
                    .tint(Theme.mint)
                    .card()
                    .comesIn(2)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xl)
            .padding(.bottom, Theme.Spacing.md)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
    }
}
