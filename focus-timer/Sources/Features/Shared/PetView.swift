import SwiftUI

/// The pet: the posed art for the default skin, the skin's portrait otherwise. It breathes slowly
/// while idle; with Reduce Motion it holds still.
struct PetView: View {
    let skin: Skin
    let pose: Pose
    let size: CGFloat
    var breathes = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var up = false

    var body: some View {
        Image(decorative: skin.isDefault ? pose.art : skin.art)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .offset(y: up ? -Motion.breath : 0)
            .animation(breathes && !reduceMotion ? Motion.breathe : .default, value: up)
            .onAppear { up = breathes && !reduceMotion }
            .onChange(of: reduceMotion) { _, reduce in up = breathes && !reduce }
            .accessibilityHidden(true)
    }
}
