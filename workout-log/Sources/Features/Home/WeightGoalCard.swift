import SwiftUI

/// The weight goal on Home: where you are now, how far along the way to the target you have come
/// (a half-ring gauge), then the target and the days left on the plan. Tapping + logs a weigh-in.
struct WeightGoalCard: View {
    let currentKg: Double
    let startKg: Double
    let targetKg: Double
    let goalDate: Date
    let units: WeightUnit
    let onWeighIn: () -> Void

    private var share: Double {
        let total = targetKg - startKg
        guard abs(total) > 0.05 else { return 1 }
        return min(max((currentKg - startKg) / total, 0), 1)
    }

    private var daysLeft: Int {
        // Whole calendar days, so a goal 12 weeks away reads 84 days all through the first day.
        let calendar = DateMath.calendar
        return max(calendar.dateComponents([.day], from: calendar.startOfDay(for: .now), to: calendar.startOfDay(for: goalDate)).day ?? 0, 0)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: Theme.Spacing.md) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text("Current weight")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                    Text(Formats.weight(currentKg, units))
                        .font(Theme.Typeface.numeralMedium)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(Theme.Fit.number)
                    Button(action: onWeighIn) {
                        Label("Log weight", systemImage: "plus.circle.fill")
                            .font(Theme.Typeface.label)
                            .foregroundStyle(Theme.accent)
                            .frame(minHeight: Theme.Size.tapTarget)
                            .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                GoalGauge(share: share)
                    .fixedSize()
            }
            .padding(Theme.Spacing.md)
            TableDivider()
            row(symbol: "scope", title: "Target weight", value: Formats.weight(targetKg, units))
            TableDivider()
            row(symbol: "calendar", title: "Days remaining", value: Formats.count(daysLeft, "day", "days"))
        }
        .cardBackground()
    }

    private func row(symbol: String, title: String, value: String) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: symbol)
                .font(Theme.Icon.row)
                .foregroundStyle(Theme.muted)
                .frame(width: Theme.Size.iconCell)
                .accessibilityHidden(true)
            Text(title)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(value)
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
                .monospacedDigit()
        }
        .padding(.horizontal, Theme.Spacing.md)
        .frame(minHeight: Theme.Size.row)
        .accessibilityElement(children: .combine)
    }
}

/// A half ring that fills left to right, with the percentage under its arch.
struct GoalGauge: View {
    let share: Double

    var body: some View {
        ZStack(alignment: .bottom) {
            ZStack {
                Circle()
                    .trim(from: 0.5, to: 1)
                    .stroke(Theme.track, style: StrokeStyle(lineWidth: Theme.Size.ringStrokeSmall, lineCap: .round))
                Circle()
                    .trim(from: 0.5, to: 0.5 + share / 2)
                    .stroke(Theme.success, style: StrokeStyle(lineWidth: Theme.Size.ringStrokeSmall, lineCap: .round))
            }
            .frame(width: Theme.Size.goalGauge, height: Theme.Size.goalGauge)
            .padding(Theme.Size.ringStrokeSmall / 2)
            .frame(height: Theme.Size.goalGauge / 2 + Theme.Size.ringStrokeSmall, alignment: .top)
            .clipped()
            Text(share, format: .percent.precision(.fractionLength(0)))
                .font(Theme.Typeface.numeralSmall)
                .foregroundStyle(Theme.ink)
        }
        .animation(Motion.fill, value: share)
        .accessibilityElement()
        .accessibilityLabel("Progress to goal")
        .accessibilityValue(Text(share, format: .percent.precision(.fractionLength(0))))
    }
}
