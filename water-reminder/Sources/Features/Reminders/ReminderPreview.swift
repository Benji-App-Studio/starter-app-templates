import SwiftUI

/// What a reminder looks like when it arrives: a small still glass as the app's mark, the app name,
/// the time of the first reminder, and the real title and line it carries.
struct ReminderPreview: View {
    let time: String

    private var title: String { ReminderConfig.firstTitle }
    private var line: String { ReminderConfig.bodies.first ?? "" }

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            StillGlass(level: Theme.Fill.reminder)
                .frame(width: Theme.Size.reminderGlass)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                        appName
                        Spacer(minLength: 0)
                        timeLabel
                    }
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        appName
                        timeLabel
                    }
                }
                Text(title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text(line)
                    .font(Theme.Typeface.subheadline)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Example reminder")
        .accessibilityValue("At \(time). \(title). \(line)")
    }

    private var appName: some View {
        Text(AppConfig.name)
            .font(Theme.Typeface.caption.weight(.semibold))
            .foregroundStyle(Theme.secondary)
            .lineLimit(1)
    }

    private var timeLabel: some View {
        Text(time)
            .font(Theme.Typeface.caption)
            .monospacedDigit()
            .foregroundStyle(Theme.secondary)
            .lineLimit(1)
    }
}
