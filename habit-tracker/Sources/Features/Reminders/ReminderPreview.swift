import SwiftUI

/// What a reminder looks like: the name of the habit, the line every reminder has, and its time.
struct ReminderPreview: View {
    let habitName: String
    let time: String

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            DotView(size: 44)
            VStack(alignment: .leading, spacing: 2) {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                        title.lineLimit(1)
                        Spacer(minLength: 0)
                        clock
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        title
                        clock
                    }
                }
                Text(ReminderScheduler.body)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .card()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Example reminder")
        .accessibilityValue("\(habitName), at \(time). \(ReminderScheduler.body)")
    }

    private var title: some View {
        Text(habitName)
            .font(Theme.Typeface.bodyStrong)
            .foregroundStyle(Theme.ink)
    }

    private var clock: some View {
        Text(time)
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.secondary)
            .monospacedDigit()
            .lineLimit(1)
    }
}
