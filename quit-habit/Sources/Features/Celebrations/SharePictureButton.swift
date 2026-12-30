import SwiftUI

/// Share, for a picture that is drawn once the page has come to rest.
struct SharePictureButton: View {
    let card: ShareCard
    /// With its word, as a row in a card, or only the symbol on the sky.
    var showsTitle = false
    @State private var picture: Image?

    var body: some View {
        Group {
            if let picture {
                ShareLink(item: picture, preview: SharePreview(card.title, image: picture)) { label }
            } else {
                label.opacity(Theme.Fade.disabled)
            }
        }
        .buttonStyle(PressStyle())
        .task {
            guard picture == nil else { return }
            try? await Task.sleep(for: Motion.beforePicture)
            picture = card.picture()
        }
    }

    @ViewBuilder private var label: some View {
        if showsTitle {
            Label("Share as a picture", systemImage: "square.and.arrow.up")
                .font(Theme.Typeface.labelStrong)
                .foregroundStyle(Theme.accentInk)
                .frame(minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
        } else {
            Label("Share", systemImage: "square.and.arrow.up")
                .labelStyle(.iconOnly)
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .background(Theme.onSky, in: .circle)
                .contentShape(.circle)
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        }
    }
}
