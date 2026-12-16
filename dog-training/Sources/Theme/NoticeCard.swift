import SwiftUI

/// The card a `Notice` shows: Biscuit when there is a pose, a centred title and message, and OK.
struct NoticeCard: View {
    let notice: Notice
    let onDismiss: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            if let pose = notice.pose {
                Mascot(pose: pose, size: Theme.Size.cardArt)
            }
            VStack(spacing: Theme.Spacing.xs) {
                Text(notice.title)
                    .font(Theme.Typeface.title2)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(notice.message)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            PrimaryButton(title: "OK", action: onDismiss)
                .padding(.top, Theme.Spacing.xs)
        }
        .frame(maxWidth: .infinity)
    }
}
