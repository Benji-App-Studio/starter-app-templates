import SwiftUI

/// Posy, the app's flower-bud buddy, in one of its poses. Art comes from Sume (see the README).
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
