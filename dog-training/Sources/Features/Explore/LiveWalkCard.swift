import SwiftUI

/// "Every walk is bonding time": opens the Walks tab.
struct LiveWalkCard: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.md) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text("Live walking")
                        .font(Theme.Typeface.title3)
                        .foregroundStyle(Theme.ink)
                    Text("Every walk is bonding time. Track the route, time and distance.")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.muted)
                        .multilineTextAlignment(.leading)
                    Text("Start walking")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.onAccent)
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(minHeight: Theme.Size.tapTarget)
                        .background(Theme.accent, in: .capsule)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Mascot(pose: .walk, size: Theme.Size.smallArt)
            }
            .padding(Theme.Spacing.lg)
            .background(Theme.mintSoft, in: .rect(cornerRadius: Theme.Radius.card))
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle())
    }
}
