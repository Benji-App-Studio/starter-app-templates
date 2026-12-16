import SwiftUI

/// Two portraits side by side with Before / After tags and a VS badge between them.
struct BeforeAfterPair: View {
    let pair: Int
    var labels = ["Before", "After"]
    var showsBadge = true
    /// A fixed height: each portrait fills its half and is cropped, instead of keeping 4:5.
    var height: CGFloat?
    /// Extra room under the tags, for a page that rises over the pair's lower edge.
    var tagLift: CGFloat = 0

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
        portrait(art)
            .overlay(alignment: .bottom) {
                Text(label)
                    .font(Theme.Typeface.badge)
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, Theme.Spacing.xs)
                    .padding(.vertical, Theme.Spacing.xxs)
                    .background(Theme.surface.opacity(0.85), in: .capsule)
                    .padding(.bottom, Theme.Spacing.xs + tagLift)
            }
    }

    @ViewBuilder private func portrait(_ art: String) -> some View {
        if let height {
            Color.clear
                .frame(maxWidth: .infinity)
                .frame(height: height)
                .overlay(alignment: .top) { Image(decorative: art).resizable().scaledToFill() }
                .clipped()
        } else {
            Image(decorative: art)
                .resizable()
                .aspectRatio(4 / 5, contentMode: .fit)
        }
    }
}
