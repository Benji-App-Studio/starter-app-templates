import SwiftUI

/// A bronze illustration on its dark plinth, so it reads the same in light and dark appearance.
struct ArtPlate: View {
    let name: String
    var height: CGFloat = Theme.Size.stepArt
    var radius: CGFloat = Theme.Radius.card
    var contentMode: ContentMode = .fill

    var body: some View {
        Theme.stage
            .frame(height: height)
            .frame(maxWidth: .infinity)
            .overlay {
                Image(decorative: name)
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
            }
            .clipShape(.rect(cornerRadius: radius))
            .accessibilityHidden(true)
    }
}
