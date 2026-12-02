import SwiftUI

/// One day standing on History's sill: its share of that day's goal printed above ("82%", or "–"
/// for a day with nothing logged), and its glass filled to that share. A full glass is that day's
/// goal; reached days print their share in the accent's ink, and the number says so too.
struct SillDay: View {
    let summary: DaySummary

    private var percent: String {
        guard summary.totalMl > 0 else { return "–" }
        let share = Double(summary.totalMl) / Double(max(1, summary.goalMl))
        return "\(Int((share * 100).rounded()))%"
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Text(percent)
                .font(Theme.Typeface.scale.weight(summary.reached ? .semibold : .medium))
                .monospacedDigit()
                .foregroundStyle(summary.reached ? Theme.accentInk : Theme.secondary)
                .lineLimit(1)
                .minimumScaleFactor(Theme.Scale.line)
            StillGlass(level: summary.fraction)
                .frame(maxWidth: Theme.Size.weekGlassMax)
        }
        .frame(maxWidth: .infinity)
    }
}
