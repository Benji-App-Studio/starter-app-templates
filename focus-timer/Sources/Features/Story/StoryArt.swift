import SwiftUI

/// What sits in the middle of a step: the pet on its cloud, or small in a furnished room. The oven
/// glows behind it on the baking step.
struct StoryArt: View {
    let pose: Pose
    let skin: Skin
    /// The pet's size on its cloud; the rest follows it.
    var size: CGFloat = Theme.Size.storyPose
    var showsRoom = false
    var ovenIsOn = false

    var body: some View {
        ZStack(alignment: .bottom) {
            if showsRoom {
                StoryRoom()
            } else {
                Image(decorative: "ui-cloud")
                    .resizable()
                    .scaledToFit()
                    .frame(width: size * 1.15)
                    .opacity(ovenIsOn ? Theme.Opacity.nightCloud : 1)
            }
            PetView(skin: skin, pose: pose, size: petSize)
                .background {
                    if ovenIsOn { OvenGlow(isOn: true, pet: petSize).transition(.opacity) }
                }
                .padding(.bottom, showsRoom ? size * 0.32 : size * 0.09)
        }
        .frame(height: size * (showsRoom ? 1.5 : 1.35))
        .accessibilityHidden(true)
    }

    private var petSize: CGFloat { showsRoom ? size * 0.5 : size }
}
