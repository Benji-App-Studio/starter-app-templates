import SwiftUI

/// One run: how long it lasted, with a bar against the longest run, when, what it kept, the furthest
/// milestone it reached, and the note left with the slip.
struct AttemptRow: View {
    let attempt: Attempt
    let now: Date
    let habit: Habit
    let currency: QuitCurrency
    /// The longest run so far, which the bar measures against.
    let longest: TimeInterval
    let isFirst: Bool

    var body: some View {
        let savings = attempt.savings(at: now)
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
            Circle()
                .fill(attempt.isCurrent ? Theme.accent : Theme.sunken)
                .frame(width: Theme.Size.dot, height: Theme.Size.dot)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                HStack(alignment: .firstTextBaseline) {
                    Text(DurationText.long(savings.elapsed))
                        .font(Theme.Typeface.labelStrong)
                        .foregroundStyle(Theme.ink)
                        .monospacedDigit()
                        .lineLimit(1)
                    Spacer(minLength: Theme.Spacing.xs)
                    if attempt.isCurrent {
                        Text("Now")
                            .font(Theme.Typeface.caption.weight(.semibold))
                            .foregroundStyle(Theme.accentInk)
                    }
                }
                MeterBar(
                    value: longest > 0 ? savings.elapsed / longest : 0,
                    tint: attempt.isCurrent ? Theme.accent : Theme.pastRun,
                    height: Theme.Size.thinBar
                )
                .padding(.vertical, Theme.Spacing.xxs)
                Text(dateRange)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                Text("\(currency.format(savings.money, fractionDigits: 0)) kept, \(habit.units(savings.units)) \(habit.avoidedLabel)")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                if let furthest = MilestoneProgress(startedAt: attempt.startedAt, now: attempt.endedAt ?? now).reached.last {
                    Label("Reached \(furthest.title)", systemImage: "flag")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
                if let note = attempt.note {
                    Label(note, systemImage: "text.quote")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .lineLimit(2)
                        .padding(.top, Theme.Spacing.xxs)
                }
            }
        }
        .padding(.vertical, Theme.Spacing.sm)
        .overlay(alignment: .top) {
            Rectangle().fill(Theme.hairline).frame(height: isFirst ? 0 : Theme.Stroke.hairline)
        }
        .accessibilityElement(children: .combine)
    }

    private var dateRange: String {
        let start = attempt.startedAt.formatted(.dateTime.month(.abbreviated).day().hour().minute())
        guard let end = attempt.endedAt else { return "Since \(start)" }
        return "\(start) to \(end.formatted(.dateTime.month(.abbreviated).day()))"
    }
}
