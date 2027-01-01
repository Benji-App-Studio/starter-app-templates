import SwiftUI

/// A decorative picture from the asset catalog (all made for BiteCount). Hidden from VoiceOver; the text
/// next to it carries the meaning.
struct Art: View {
    let name: String
    let height: CGFloat

    init(_ name: String, height: CGFloat) {
        self.name = name
        self.height = height
    }

    var body: some View {
        Image(name)
            .resizable()
            .scaledToFit()
            .frame(maxHeight: height)
            .accessibilityHidden(true)
    }
}
