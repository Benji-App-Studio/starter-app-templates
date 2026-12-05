import SwiftUI

/// Biscuit, the app's puppy, in one of its poses. Art comes from Sume (see the README).
struct Mascot: View {
    let pose: MascotPose
    var size: CGFloat = Theme.Size.stepArt

    var body: some View {
        Image(pose.assetName)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}
