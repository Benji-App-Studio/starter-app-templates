import SwiftUI

/// "CYCLE DAY" with a small ring that fills through the cycle and the day number in the middle.
struct CycleDayCard: View {
    let math: CycleMath

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text("CYCLE DAY")
                .font(Theme.Typeface.badge)
                .foregroundStyle(Theme.violet)
            Spacer(minLength: 0)
            CycleRing(
                progress: progress,
                color: math.info(for: .now).phase?.color ?? Theme.accent,
                size: Theme.Size.cardRing,
                lineWidth: Theme.Stroke.ring
            ) {
                Text(math.cycleDay.map(String.init) ?? "–")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
            }
            .frame(maxWidth: .infinity)
        }
        .padding(Theme.Spacing.sm)
        .frame(width: Theme.Size.carouselCard, height: Theme.Size.carouselCard)
        .background(Theme.violetSoft, in: .rect(cornerRadius: Theme.Radius.row))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(math.cycleDay.map { "Cycle day \($0)" } ?? "Cycle day unknown")
        .accessibilityHint("Opens what this day of your cycle means")
    }

    private var progress: Double {
        guard let day = math.cycleDay else { return 0 }
        return min(Double(day) / Double(max(math.averageCycle, 1)), 1)
    }
}
