import SwiftUI

/// The top of the live log: leave (chevron down), the clock in the middle (the workout's elapsed time,
/// or REST and the countdown while resting) and the raised Finish arrow. Under it, sets checked of
/// planned and the volume so far, with a bar that fills as you go.
struct LoggerHeader: View {
    let workout: Workout
    let timer: RestTimer
    let units: WeightUnit
    let onLeave: () -> Void
    let onFinish: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var done: Int { workout.sets.count(where: \.completed) }
    private var total: Int { workout.sets.count }

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            HStack(spacing: Theme.Spacing.sm) {
                Button("Leave workout", systemImage: "chevron.down", action: onLeave)
                    .labelStyle(.iconOnly)
                    .font(Theme.Icon.large)
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .contentShape(.rect)
                    .buttonStyle(PressStyle())
                clock
                    .frame(maxWidth: .infinity)
                Button(action: onFinish) {
                    Image(systemName: "arrow.right")
                        .font(Theme.Icon.large)
                        .foregroundStyle(Theme.onAccent)
                        .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget - Theme.Size.buttonLip)
                        .contentShape(.rect)
                }
                .buttonStyle(RaisedButtonStyle())
                .accessibilityLabel("Finish workout")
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
    }

    @ViewBuilder private var clock: some View {
        if let endsAt = timer.endsAt, !timer.isDone {
            HStack(spacing: Theme.Spacing.xs) {
                Label("Rest", systemImage: "timer")
                    .textCase(.uppercase)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.accent)
                Text(timerInterval: min(Date.now, endsAt)...endsAt, countsDown: true)
                    .font(Theme.Typeface.numeralSmall)
                    .foregroundStyle(Theme.ink)
                    .monospacedDigit()
                    .lineLimit(1)
            }
            .accessibilityElement(children: .combine)
            .transition(.opacity)
        } else {
            Text(timerInterval: workout.startedAt...Date.distantFuture, countsDown: false)
                .font(Theme.Typeface.numeralSmall)
                .foregroundStyle(Theme.ink)
                .monospacedDigit()
                .lineLimit(1)
                .accessibilityLabel("Workout time")
                .transition(.opacity)
        }
    }
}
