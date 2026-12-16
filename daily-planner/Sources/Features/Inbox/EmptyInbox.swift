import SwiftUI

/// An empty inbox: a resting Lumi, what the inbox is for, and a soft button to add the first one.
struct EmptyInbox: View {
    let onAdd: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Image(decorative: "lumi-wave")
                .resizable()
                .scaledToFit()
                .frame(height: 150)
                .accessibilityHidden(true)
            Text("Your Loose Ends")
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
                .padding(.top, Theme.Spacing.xs)
            Text("Things to do someday, with no time yet. Give one a time when you're ready.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
            Button(action: onAdd) {
                Label("New Inbox Task", systemImage: "plus.circle.fill")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(.tint)
                    .padding(.horizontal, Theme.Spacing.lg)
                    .frame(minHeight: 48)
                    .background(.tint.opacity(0.12), in: .capsule)
                    .contentShape(.capsule)
            }
            .buttonStyle(PressStyle())
            .padding(.top, Theme.Spacing.sm)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.xl)
    }
}
