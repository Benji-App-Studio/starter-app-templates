import SwiftUI

/// An empty inbox.
struct EmptyInbox: View {
    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Image(decorative: "lumi-wave")
                .resizable()
                .scaledToFit()
                .frame(height: 160)
                .accessibilityHidden(true)
            Text("Inbox zero.")
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
            Text("Anything you add above waits here until you give it a time.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.xl)
    }
}
