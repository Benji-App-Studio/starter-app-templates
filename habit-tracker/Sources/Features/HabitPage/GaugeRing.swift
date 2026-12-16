import SwiftUI

/// The big ring on the habit page: the icon on top, today's value between faint −/+, and
/// "/goal unit" underneath.
struct GaugeRing: View {
    let habit: Habit
    let value: Int
    /// −1 or +1 from the faint buttons inside the ring.
    let step: (Int) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var progress: Double {
        habit.kind == .build
            ? Double(value) / Double(max(habit.goal, 1))
            : (value <= habit.goal ? 1 : 0)
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Theme.surface, lineWidth: Theme.Size.gaugeStroke)
                .shadow(color: habit.color.solid.opacity(0.12), radius: 12, y: 6)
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
                HStack(spacing: Theme.Spacing.xs) {
                    stepButton(-1, symbol: "minus", label: "One less").disabled(value == 0)
                    Text(value, format: .number)
                        .font(Theme.Typeface.numeral)
                        .monospacedDigit()
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .frame(maxWidth: .infinity)
                        .contentTransition(.numericText(value: Double(value)))
                        .animation(Motion.unlessReduced(Motion.fill, reduceMotion), value: value)
                    stepButton(1, symbol: "plus", label: "One more")
                }
                Text(habit.unit.isEmpty ? "/\(habit.goal)" : "/\(habit.goal) \(habit.unit)")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .lineLimit(1)
            }
            .padding(Theme.Size.gaugeStroke + Theme.Spacing.xs)
        }
        .frame(width: Theme.Size.gauge, height: Theme.Size.gauge)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(habit.name)
        .accessibilityValue(habit.progressText(on: .now))
    }

    private func stepButton(_ delta: Int, symbol: String, label: String) -> some View {
        Button { step(delta) } label: {
            Image(systemName: symbol)
                .font(.system(size: Theme.Size.tapTarget * 0.4, weight: .light))
                .foregroundStyle(Theme.muted)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }
}
