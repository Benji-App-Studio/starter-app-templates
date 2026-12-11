import SwiftUI

/// A spot illustration on its soft plate, so it reads the same in light and dark appearance.
struct ArtPlate: View {
    let name: String
    var height: CGFloat = Theme.Size.stepArt
    var radius: CGFloat = Theme.Radius.card
    var contentMode: ContentMode = .fit
    var plate: Color = Theme.stage

    var body: some View {
        plate
            .frame(height: height)
            .frame(maxWidth: .infinity)
            .overlay {
                Image(decorative: name)
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
                    .padding(contentMode == .fit ? Theme.Spacing.sm : 0)
            }
            .clipShape(.rect(cornerRadius: radius))
            .accessibilityHidden(true)
    }
}
