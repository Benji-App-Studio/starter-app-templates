import SwiftUI

/// A furnished sample room behind the pet in the last beats of the story.
struct StoryRoom: View {
    private static let sample: [String] = ["window-round", "painting-field", "plant", "shelf", "rug-round", "mushroom-lamp", "fairy-lights"]

    var body: some View {
        RoomArt(items: Self.sample.compactMap(Catalog.item))
            .frame(width: Theme.Size.storyPose * 1.5)
    }
}
