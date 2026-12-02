import SwiftUI

/// One written day in the list: the face, the mood and date, the line and the tags.
struct EntryRow: View {
    let checkIn: CheckIn

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            MoodFace(progress: checkIn.mood.progress, size: Theme.Size.smallFace)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                AdaptiveStack(verticalAlignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                    Text(checkIn.mood.label)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Text("\(DayKey.weekday(checkIn.day)), \(DayKey.short(checkIn.day))")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .lineLimit(1)
                }
                if !checkIn.note.isEmpty {
                    Text(checkIn.note)
                        .font(Theme.Typeface.journalSmall)
                        .foregroundStyle(Theme.ink)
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
            Spacer(minLength: 0)
        }
        .padding(.vertical, Theme.Spacing.sm)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}
