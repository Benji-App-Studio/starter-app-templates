import SwiftUI

/// A diagonal sash across the card's top-left corner, like a sale sticker. The card clips it.
struct CornerRibbon: View {
    let text: String

    var body: some View {
        Text(text)
            .font(Theme.Typeface.headline.weight(.heavy))
            .foregroundStyle(.white)
            .frame(width: 160, height: 30)
            .background(Theme.accent)
            .rotationEffect(.degrees(-45))
            .offset(x: -42, y: 14)
            .frame(width: 110, height: 110, alignment: .topLeading)
            .accessibilityLabel("\(text) off")
    }
}
