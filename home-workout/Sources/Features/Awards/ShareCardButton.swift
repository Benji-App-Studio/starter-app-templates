import SwiftUI

/// Opens the system share sheet with a picture of the card. The picture is drawn once, on the phone.
struct ShareCardButton: View {
    let card: ShareCard
    @State private var picture: Image?

    var body: some View {
        ZStack {
            if let picture {
                ShareLink(item: picture, preview: SharePreview(card.title, image: picture)) { label }
                    .buttonStyle(PressStyle())
            } else {
                label.opacity(0.4)
            }
        }
        .onAppear { picture = picture ?? card.image }
    }

    private var label: some View {
        Label("Share", systemImage: "square.and.arrow.up")
            .font(Theme.Typeface.headline)
            .foregroundStyle(Theme.accent)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
            .contentShape(.rect)
    }
}
