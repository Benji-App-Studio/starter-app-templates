import SwiftUI

/// A bundled illustration, scaled to fit. Decorative unless a label is given.
struct ArtImage: View {
    let name: String
    var label: String?

    var body: some View {
        if let label {
            Image(name)
                .resizable()
                .scaledToFit()
                .accessibilityLabel(label)
        } else {
            Image(decorative: name)
                .resizable()
                .scaledToFit()
                .accessibilityHidden(true)
        }
    }
}
