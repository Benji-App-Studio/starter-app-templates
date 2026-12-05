import SwiftUI

/// Quill, the app's hedgehog, in one of its poses. Art comes from Sume (see the README). With
/// `breathes` on, Quill slowly grows and settles while idle; Reduce Motion keeps it still.
struct Mascot: View {
    let pose: MascotPose
    var size: CGFloat = Theme.Size.stepArt
    var breathes = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        if breathes && !reduceMotion {
            art.phaseAnimator([false, true]) { view, grown in
                view.scaleEffect(grown ? Motion.breathScale : 1, anchor: .bottom)
            } animation: { _ in
                .easeInOut(duration: Motion.breath / 2)
            }
            .accessibilityHidden(true)
        } else {
            art
        }
    }

    private var art: some View {
        Image(pose.assetName)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}
