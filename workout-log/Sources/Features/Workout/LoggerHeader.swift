import SwiftUI

/// The top of the live log: leave (chevron down), the time since the start in the middle and the raised
/// Finish arrow. Under it, sets checked of
/// planned and the volume so far, with a bar that fills as you go.
struct LoggerHeader<Leave: View, Finish: View>: View {
    let workout: Workout
    let units: WeightUnit
    @ViewBuilder let leave: Leave
    @ViewBuilder let finish: Finish

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var done: Int { workout.sets.count(where: \.completed) }
    private var total: Int { workout.sets.count }

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            HStack(spacing: Theme.Spacing.sm) {
                leave
                Text(timerInterval: workout.startedAt...Date.distantFuture, countsDown: false)
                    .font(Theme.Typeface.numeralSmall)
                    .foregroundStyle(Theme.ink)
                    .monospacedDigit()
                    .multilineTextAlignment(.center)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity)
                    .accessibilityLabel("Workout time")
                finish
            }
            HStack(spacing: Theme.Spacing.sm) {
                Text(workout.name)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("\(done)/\(total) sets · \(Formats.volume(workout.volumeKg, units)) \(units.rawValue)")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Fit.label)
            }
            .accessibilityElement(children: .combine)
            FillBar(value: total == 0 ? 0 : Double(done) / Double(total), tint: Theme.success, height: Theme.Size.xxsBar)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.xs)
        .padding(.bottom, Theme.Spacing.sm)
        .background(Theme.background)
        .animation(reduceMotion ? nil : Motion.step, value: done)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}
