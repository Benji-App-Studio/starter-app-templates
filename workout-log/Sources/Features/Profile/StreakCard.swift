import SwiftUI

/// Streaks: this week's dots, the current and best streak, and Kip with a nudge.
struct StreakCard: View {
    let current: Int
    let best: Int
    let days: [(day: Date, trained: Bool)]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Label("Streaks", systemImage: "flame.fill")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            ProfileDayStrip(days: days, tint: Theme.gold)
            HStack(alignment: .center, spacing: Theme.Spacing.md) {
                VStack(spacing: Theme.Spacing.sm) {
                    figure(current, label: "Now")
                    figure(best, label: "Best")
                }
                Mascot(pose: current > 0 ? .flex : .wave, size: Theme.Size.profileStreakMascot)
                    .accessibilityHidden(true)
                Text(line)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(Theme.Spacing.sm)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .overlay {
                        RoundedRectangle(cornerRadius: Theme.Radius.table).strokeBorder(Theme.hairline, lineWidth: Theme.Line.hairline)
                    }
            }
        }
        .padding(Theme.Spacing.md)
        .cardBackground()
    }

    private func figure(_ value: Int, label: String) -> some View {
        VStack(spacing: Theme.Spacing.hair) {
            Text("\(value)")
                .font(Theme.Typeface.numeralSmall)
                .foregroundStyle(Theme.gold)
                .contentTransition(.numericText())
            Text(label)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(label) streak, \(Formats.count(value, "day", "days"))")
    }

    private var line: String {
        switch current {
        case 0: "Log a workout today to start a streak."
        case 1: "Day one. Come back within \(ProgressMath.allowedRest + 1) days to keep it going."
        default: "\(current) days strong. Rest days are fine, just not more than \(ProgressMath.allowedRest) in a row."
        }
    }
}
