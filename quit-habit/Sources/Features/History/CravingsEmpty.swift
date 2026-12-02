import SwiftUI

/// The week chart's empty state: the breath symbol in the palette, one sentence, and the way in.
struct CravingsEmpty: View {
    /// Nil when there is no running counter to log a craving against.
    let onCraving: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(alignment: .center, spacing: Theme.Spacing.md) {
                Image(systemName: "wind")
                    .font(.title3)
                    .foregroundStyle(Theme.accent)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .background(Theme.accentWash, in: .circle)
                    .accessibilityHidden(true)
                Text("No cravings logged this week. When one comes, a minute of breathing gets you through, and it shows up here.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let onCraving {
                QuietButton(title: "I have a craving now", action: onCraving)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                    .overlay {
                        RoundedRectangle(cornerRadius: Theme.Radius.control)
                            .strokeBorder(Theme.hairline, lineWidth: Theme.Stroke.hairline)
                    }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(minHeight: Theme.Size.chart, alignment: .top)
    }
}
