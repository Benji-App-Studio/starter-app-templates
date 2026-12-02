import SwiftUI

/// The counter as it will be, waiting at 0. Its three lines are reserved from the first step and
/// fill in as the questions are answered, so nothing under the preview ever shifts. On the plan step
/// it runs to 30 days while the ring closes.
struct CounterPreview: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let answers: [String: String]
    let isBuilt: Bool

    var body: some View {
        let profile = QuitProfile(answers: answers)
        let habit: Habit? = answers["habit"] == nil ? nil : profile.habit.habit
        let month = Savings.projected(unitsPerDay: Double(profile.unitsPerDay), costPerDay: profile.costPerDay, days: Double(Savings.firstMonthDays))
        let days = isBuilt ? Savings.firstMonthDays : 0

        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(spacing: Theme.Spacing.md) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(habit?.freeLabel ?? "Time free")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.accentInk)
                        .contentTransition(.opacity)
                    HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                        Text(days, format: .number)
                            .font(Theme.Typeface.previewNumeral)
                            .foregroundStyle(Theme.ink)
                            .monospacedDigit()
                            .contentTransition(reduceMotion ? .opacity : .numericText(value: Double(days)))
                        Text("days")
                            .font(Theme.Typeface.label)
                            .foregroundStyle(Theme.secondary)
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Scale.figure)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                CounterRing(progress: isBuilt ? 1 : 0, isComplete: isBuilt, lineWidth: Theme.Size.dot, fillAnimation: Motion.build) {
                    Color.clear
                }
                .frame(width: Theme.Size.previewRing)
            }
            Rectangle()
                .fill(Theme.hairline)
                .frame(height: Theme.Stroke.hairline)
            VStack(spacing: Theme.Spacing.xs) {
                PreviewLine(
                    symbol: habit?.symbol ?? "circle.dotted",
                    title: "Counting",
                    value: habit.map { $0.unitMany.prefix(1).uppercased() + $0.unitMany.dropFirst() }
                )
                PreviewLine(
                    symbol: "calendar",
                    title: habit.map { "\($0.avoidedCaption), first \(Savings.firstMonthDays) days" } ?? "Not had, first \(Savings.firstMonthDays) days",
                    value: answers["amount"] == nil ? nil : Int(month.units.rounded(.down)).formatted()
                )
                PreviewLine(
                    symbol: "banknote",
                    title: "Kept, first \(Savings.firstMonthDays) days",
                    value: answers["spend"] == nil ? nil : profile.currency.format(month.money, fractionDigits: 0)
                )
            }
        }
        .padding(Theme.Spacing.panel)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.card)
                .strokeBorder(Theme.hairline, lineWidth: Theme.Stroke.hairline)
        }
        .animation(Motion.step, value: answers)
        .animation(reduceMotion ? nil : Motion.build, value: isBuilt)
    }
}
