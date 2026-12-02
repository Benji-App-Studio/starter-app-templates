import SwiftUI

/// "How far in am I": the live clock, sets done of planned, volume so far, and a progress bar.
struct WorkoutStatsStrip: View {
    let workout: Workout
    let units: WeightUnit

    private var done: Int { workout.sets.count(where: \.completed) }
    private var total: Int { workout.sets.count }
    private var fraction: Double { total == 0 ? 0 : Double(done) / Double(total) }

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            TablePanel {
                HStack(spacing: 0) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text("Time")
                            .font(Theme.Typeface.column)
                            .foregroundStyle(Theme.muted)
                        Text(timerInterval: workout.startedAt...Date.distantFuture, countsDown: false)
                            .font(Theme.Typeface.numeralSmall)
                            .foregroundStyle(Theme.ink)
                            .monospacedDigit()
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(Theme.Spacing.sm)
                    .accessibilityElement(children: .combine)
                    divider
                    StatCell(label: "Sets", value: "\(done)/\(total)", tint: done > 0 ? Theme.accent : Theme.ink)
                    divider
                    StatCell(label: "Volume", value: Formats.volume(workout.volumeKg, units), unit: units.rawValue)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            Capsule()
                .fill(Theme.raised)
                .frame(height: Theme.Size.xxsBar)
                .overlay(alignment: .leading) {
                    Capsule()
                        .fill(Theme.accent)
                        .scaleEffect(x: fraction, y: 1, anchor: .leading)
                }
                .animation(Motion.step, value: fraction)
                .accessibilityElement()
                .accessibilityLabel("Sets done")
                .accessibilityValue("\(done) of \(total)")
        }
        .animation(Motion.quick, value: done)
        .animation(Motion.quick, value: workout.volumeKg)
    }

    private var divider: some View {
        Rectangle()
            .fill(Theme.hairline)
            .frame(width: Theme.Line.hairline)
            .accessibilityHidden(true)
    }
}
