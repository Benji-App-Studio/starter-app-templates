import SwiftUI

/// "Share Affirmation": the card as it will look, then the system share sheet.
struct AffirmationShareSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.displayScale) private var displayScale
    let text: String

    var body: some View {
        let card = ShareCardView(text: text, caption: "Daily affirmation")
        VStack(spacing: Theme.Spacing.lg) {
            HStack {
                Text("Share Affirmation")
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                Spacer()
                CircleIconButton(symbol: "xmark", label: "Close") { dismiss() }
            }
            Spacer()
            card
                .compositingGroup()
                .shadow(color: Theme.shadow, radius: 16, y: 6)
            Spacer()
            ShareLink(item: card.image(scale: displayScale), preview: SharePreview(text, image: card.image(scale: 1))) {
                Label("Share", systemImage: "square.and.arrow.up")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.onAccent)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
                    .background(Theme.accent, in: .capsule)
            }
            .buttonStyle(PressStyle())
        }
        .padding(Theme.Spacing.gutter)
        .paperBackground()
    }
}
