import SwiftUI

/// A bundled illustration, decorative to VoiceOver.
struct ArtImage: View {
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
            .frame(height: height)
            .accessibilityHidden(true)
    }
}
