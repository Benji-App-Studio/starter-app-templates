import SwiftUI

/// A drawn sample of the reminder the reader is about to schedule.
struct NotificationPreview: View {
    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            Image(systemName: "book.fill")
                .font(.body)
                .foregroundStyle(Theme.onAccent)
                .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.small))
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                HStack {
                    Text("It's reading time!")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Spacer(minLength: Theme.Spacing.xs)
                    Text("now")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
                Text("This is a friendly reminder to start a reading session!")
                    .font(Theme.Typeface.subheadline)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(Theme.Spacing.sm)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.row)
                .strokeBorder(Theme.hairline, lineWidth: Theme.Stroke.hairline)
        }
        .dynamicTypeSize(...Theme.illustrationTypeLimit)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Sample reminder: It's reading time!")
    }
}
