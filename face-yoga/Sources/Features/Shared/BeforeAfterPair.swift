import SwiftUI

/// Two portraits side by side with Before / After tags and a VS badge between them.
struct BeforeAfterPair: View {
    let pair: Int
    var labels = ["Before", "After"]
    var showsBadge = true

    var body: some View {
        HStack(spacing: 2) {
            half(Art.before(pair), labels[0])
            half(Art.after(pair), labels[1])
        }
        .overlay {
            if showsBadge {
                Text("VS")
                    .font(Theme.Typeface.badge)
                    .foregroundStyle(Theme.onAccent)
                    .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                    .background(Theme.accent, in: .circle)
            }
        }
        .accessibilityElement()
        .accessibilityLabel("Sample portraits: \(labels[0]) and \(labels[1])")
    }

    private func half(_ art: String, _ label: String) -> some View {
        Image(art)
            .resizable()
            .aspectRatio(4 / 5, contentMode: .fit)
            .overlay(alignment: .bottom) {
                Text(label)
                    .font(Theme.Typeface.badge)
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, Theme.Spacing.xs)
                    .padding(.vertical, Theme.Spacing.xxs)
                    .background(Theme.surface.opacity(0.85), in: .capsule)
                    .padding(.bottom, Theme.Spacing.xs)
            }
    }
}
