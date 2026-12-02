import SwiftUI

/// The week with no cravings: the chart frame still shows the seven days on their baseline, then
/// one line and the way into the craving screen.
struct CravingsEmpty: View {
    let days: [DayCount]
    /// Nil when there is no running counter to log a craving against.
    let onCraving: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            CravingsChart(days: days, peak: 0, summary: "None this week.")
            if let onCraving {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text("When one comes, a minute of breathing gets you through, and it shows up here.")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    QuietButton(title: "I have a craving now", action: onCraving)
                        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                        .overlay {
                            RoundedRectangle(cornerRadius: Theme.Radius.control)
                                .strokeBorder(Theme.hairline, lineWidth: Theme.Stroke.hairline)
                        }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
