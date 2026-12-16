import SwiftUI

/// Quill, the app's hedgehog, in one of its poses. Art comes from Sume (see the README). With
/// `breathes` on, Quill slowly grows and settles while idle; Reduce Motion keeps it still.
struct Mascot: View {
    let pose: MascotPose
    var size: CGFloat = Theme.Size.stepArt
    var breathes = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var grown = false

    private var isBreathing: Bool { breathes && !reduceMotion }

    var body: some View {
        Image(decorative: pose.assetName)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .scaleEffect(isBreathing && grown ? Motion.breathScale : 1, anchor: .bottom)
            .animation(
                isBreathing ? .easeInOut(duration: Motion.breath / 2).repeatForever(autoreverses: true) : nil,
                value: grown
            )
            .onAppear { grown = isBreathing }
            .accessibilityHidden(true)
    }
}
