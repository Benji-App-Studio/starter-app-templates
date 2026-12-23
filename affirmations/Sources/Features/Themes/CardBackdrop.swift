import SwiftUI

/// What sits behind the words of a card: a photo with its veil, or a top-to-bottom gradient.
/// `thumbnail` picks the small image for grids so a screen of tiles stays light.
struct CardBackdrop: View {
    let theme: CardTheme
    var thumbnail = false

    var body: some View {
        switch theme.background {
        case .image(let name):
            Color.black
                .overlay {
                    Image(thumbnail ? "\(name)-thumb" : name)
                        .resizable()
                        .scaledToFill()
                }
                .overlay(Color.black.opacity(theme.scrim))
                .clipped()
                .accessibilityHidden(true)
        case .gradient(let stops):
            LinearGradient(colors: stops.map { Color(hex: $0) }, startPoint: .top, endPoint: .bottom)
                .accessibilityHidden(true)
        }
    }
}
