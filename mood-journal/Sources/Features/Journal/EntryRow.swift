import SwiftUI

/// One written day, like a diary entry: the date painted over in the day's mood in the margin, then
/// the mood, the line in the serif and the tags, with a rule under it.
struct EntryRow: View {
    let checkIn: CheckIn

    @ScaledMetric(relativeTo: .title3) private var dabSize = Theme.Size.dab

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            VStack(spacing: Theme.Spacing.xxs) {
                DayDab(mood: checkIn.mood, seed: DayKey.seed(checkIn.day)) {
                    Text(DayKey.dayOfMonth(checkIn.day), format: .number)
                        .font(Theme.Typeface.section)
                        .foregroundStyle(Theme.ink)
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
                .frame(width: dabSize, height: dabSize)
                Text(DayKey.weekday(checkIn.day))
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(width: dabSize)

            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(checkIn.mood.label)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                if !checkIn.note.isEmpty {
                    Text(checkIn.note)
                        .font(Theme.Typeface.journalSmall)
                        .foregroundStyle(Theme.ink)
                        .lineSpacing(Theme.Spacing.xxs)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                if !checkIn.tags.isEmpty {
                    Text(checkIn.tags.formatted(.list(type: .and, width: .narrow)))
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .lineLimit(1)
                }
            }
            .padding(.top, Theme.Spacing.xxs)
            Spacer(minLength: 0)
        }
        .padding(.vertical, Theme.Spacing.sm)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Theme.hairline)
                .frame(height: Theme.Size.hairline)
        }
        .contentShape(.rect)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
    }

    private var label: String {
        var parts = ["\(checkIn.mood.label), \(DayKey.long(checkIn.day))"]
        if !checkIn.note.isEmpty { parts.append(checkIn.note) }
        if !checkIn.tags.isEmpty { parts.append("Tags: \(checkIn.tags.formatted(.list(type: .and)))") }
        return parts.joined(separator: ". ")
    }
}
