import SwiftUI

/// Posy, the app's flower-bud buddy, in one of its poses. The art was made for this template.
struct Mascot: View {
    let pose: MascotPose
    var size: CGFloat = Theme.Size.stepArt

    var body: some View {
        Image(decorative: pose.assetName)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}
