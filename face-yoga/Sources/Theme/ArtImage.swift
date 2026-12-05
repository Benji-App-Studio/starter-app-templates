import SwiftUI

/// A bundled illustration, scaled to fit. Decorative unless a label is given.
struct ArtImage: View {
    let name: String
    var label: String?

    var body: some View {
        Image(name)
            .resizable()
            .scaledToFit()
            .accessibilityHidden(label == nil)
            .accessibilityLabel(label ?? "")
    }
}
