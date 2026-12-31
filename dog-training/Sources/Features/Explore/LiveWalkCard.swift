import SwiftUI

/// "Every walk is bonding time": Biscuit walking in the park, and the way to the Walks tab.
struct LiveWalkCard: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 0) {
                SceneStage(scenes: [.park], place: 0.6, pose: .walk, size: 130, zoom: 1.25, x: 0.62)
                    .frame(height: Theme.Size.walkScene)
                HStack(spacing: Theme.Spacing.sm) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text("Live walking")
                            .font(Theme.Typeface.title3)
                            .foregroundStyle(Theme.ink)
                        Text("Track the route, time and distance.")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                    }
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    Text("Start")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.onAccent)
                        .padding(.horizontal, Theme.Spacing.lg)
                        .frame(minHeight: Theme.Size.tapTarget)
                        .background(Theme.accent, in: .capsule)
                }
                .padding(Theme.Spacing.md)
            }
            .background(Theme.surface)
            .clipShape(.rect(cornerRadius: Theme.Radius.card))
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
    }
}
