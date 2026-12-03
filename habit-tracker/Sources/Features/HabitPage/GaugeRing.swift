import SwiftUI

/// The big ring on the habit page: the icon on top, today's value, and "/goal unit" underneath.
struct GaugeRing: View {
    let habit: Habit
    let value: Int

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var progress: Double {
        habit.kind == .build
            ? Double(value) / Double(max(habit.goal, 1))
            : (value <= habit.goal ? 1 : 0)
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Theme.surface.opacity(0.8), lineWidth: Theme.Size.gaugeStroke)
            Circle()
                .trim(from: 0, to: min(progress, 1))
                .stroke(habit.color.solid, style: StrokeStyle(lineWidth: Theme.Size.gaugeStroke, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(reduceMotion ? nil : Motion.fill, value: progress)
            VStack(spacing: Theme.Spacing.xxs) {
                Image(habit.icon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: Theme.Size.habitIconLarge, height: Theme.Size.habitIconLarge)
                    .accessibilityHidden(true)
                Text(value, format: .number)
                    .font(Theme.Typeface.numeral)
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .contentTransition(.numericText(value: Double(value)))
                    .animation(Motion.unlessReduced(Motion.fill, reduceMotion), value: value)
                Text(habit.unit.isEmpty ? "/\(habit.goal)" : "/\(habit.goal) \(habit.unit)")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .lineLimit(1)
            }
            .padding(Theme.Size.gaugeStroke + Theme.Spacing.md)
        }
        .frame(width: Theme.Size.gauge, height: Theme.Size.gauge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(habit.name)
        .accessibilityValue(habit.progressText(on: .now))
    }
}
