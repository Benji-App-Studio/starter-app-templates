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
                HStack(spacing: Theme.Spacing.section * 2) {
                    treat(Currency.cookies.icon)
                    treat(Currency.pies.icon)
                }
                .frame(maxHeight: .infinity, alignment: .top)
            case .room:
                StoryRoom()
            }
            PetView(skin: skin, pose: pose, size: Theme.Size.storyPose)
                .padding(.bottom, art == .room ? Theme.Spacing.xl : Theme.Spacing.lg)
        }
        .frame(height: art == .room ? Theme.Size.storyPose * 1.5 : Theme.Size.storyPose * 1.35)
        .accessibilityHidden(true)
    }

    private var cloud: some View {
        Image("ui-cloud")
            .resizable()
            .scaledToFit()
            .frame(width: Theme.Size.storyPose * 1.15)
    }

    private func treat(_ name: String) -> some View {
        Image(name)
            .resizable()
            .scaledToFit()
            .frame(width: 64, height: 64)
    }
}
