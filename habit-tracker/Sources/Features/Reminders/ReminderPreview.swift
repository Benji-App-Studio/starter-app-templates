import SwiftUI

/// What a reminder looks like, drawn as a card: the smiley, the habit's name, the
/// line every reminder carries and the time it arrives. It shows exactly what the app will send.
struct ReminderPreview: View {
    let habitName: String
    let time: String

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            Image("dot-smile")
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.habitIcon, height: Theme.Size.habitIcon)
                .padding(Theme.Spacing.xxs)
                .background(Theme.sunken, in: .rect(cornerRadius: Theme.Radius.small))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                        title
                        Spacer(minLength: 0)
                        timeLabel
                    }
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        title
                        timeLabel
                    }
                }
                Text(ReminderScheduler.body)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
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
            .font(Theme.Typeface.label)
            .foregroundStyle(Theme.ink)
            .lineLimit(2)
    }

    private var timeLabel: some View {
        Text(time)
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.muted)
            .monospacedDigit()
            .lineLimit(1)
    }
}
