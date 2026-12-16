import SwiftUI

/// What sits in the middle of a beat: the pet on its cloud, with treats or a room behind.
struct StoryArt: View {
    let art: StoryBeat.Art
    let pose: Pose
    let skin: Skin

    var body: some View {
        ZStack(alignment: .bottom) {
            switch art {
            case .pet:
                cloud
            case .treats:
                cloud
                // The treats float above the pet's ears, in the heading slot this beat leaves
                // empty, so nothing overlaps the pet and the pet keeps its height.
                HStack(spacing: Theme.Size.storyPose * 0.45) {
                    treat(Currency.cookies.icon).rotationEffect(.degrees(-8))
                    treat(Currency.pies.icon).rotationEffect(.degrees(8))
                }
                .frame(maxHeight: .infinity, alignment: .top)
                .offset(y: -Theme.Size.storyHeading)
            case .room:
                StoryRoom()
            }
            PetView(skin: skin, pose: pose, size: art == .room ? Theme.Size.storyPose * 0.5 : Theme.Size.storyPose)
                .padding(.bottom, art == .room ? Theme.Size.storyPose * 0.32 : Theme.Spacing.lg)
        }
        .frame(height: art == .room ? Theme.Size.storyPose * 1.5 : Theme.Size.storyPose * 1.35)
        .accessibilityHidden(true)
    }

    private var cloud: some View {
        Image(decorative: "ui-cloud")
            .resizable()
            .scaledToFit()
            .frame(width: Theme.Size.storyPose * 1.15)
    }

    private func treat(_ name: String) -> some View {
        Image(decorative: name)
            .resizable()
            .scaledToFit()
            .frame(width: Theme.Size.storyTreat, height: Theme.Size.storyTreat)
    }
}
