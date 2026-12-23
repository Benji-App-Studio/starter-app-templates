import SwiftUI

/// The top of Private journals before a code exists: a large lock and what the feature does.
struct PrivateJournalsIntro: View {
    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Image(systemName: "lock.fill")
                // A fixed size: the glyph has to stay inside its disc at every text size.
                .font(.system(size: 36, weight: .semibold))
                .foregroundStyle(Theme.background)
                .frame(width: Theme.Size.introDisc, height: Theme.Size.introDisc)
                .background(Theme.ink, in: .circle)
                .accessibilityHidden(true)
            Text("Private journals")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Text("Choose a four-digit code, then lock any journal with it. A locked journal shows a frosted cover on Home and opens only with the code.")
                .font(Theme.Typeface.subheadline)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.lg)
    }
}
