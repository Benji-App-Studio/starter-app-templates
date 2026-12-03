import SwiftUI

/// A decorative illustration from the asset catalog (all generated for BiteCount on Sume).
/// Hidden from VoiceOver; the text next to it carries the meaning.
struct Art: View {
    let name: String
    var height: CGFloat?

    init(_ name: String, height: CGFloat? = nil) {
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
