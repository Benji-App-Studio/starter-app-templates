import SwiftUI

/// Pip, the app's otter, in one of its poses. Art made for this template (see the README).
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
