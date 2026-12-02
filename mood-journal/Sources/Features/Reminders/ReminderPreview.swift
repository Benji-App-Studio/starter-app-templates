import SwiftUI

/// The reminder exactly as it will arrive, set on a slip of lifted paper: the app's face, its name,
/// the hour, and the real title and line from `JournalConfig`.
struct ReminderPreview: View {
    let hour: Int

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            MoodFace(progress: Mood.good.progress, size: Theme.Size.smallFace)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                    Text(AppConfig.name)
                        .font(Theme.Typeface.caption.weight(.medium))
                        .foregroundStyle(Theme.secondary)
                        .lineLimit(1)
                    Spacer(minLength: Theme.Spacing.xs)
                    Text(DayKey.hour(hour))
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .monospacedDigit()
                }
                Text(JournalConfig.reminderTitle)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(JournalConfig.reminderBody)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.lifted, in: .rect(cornerRadius: Theme.Radius.control))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.control)
                .strokeBorder(Theme.hairline, lineWidth: Theme.Size.hairline)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Example reminder at \(DayKey.hour(hour)): \(JournalConfig.reminderTitle) \(JournalConfig.reminderBody)")
    }
}
