import SwiftUI

/// An info page: Kip in the middle saying one line from a bubble above, optionally on light rays.
struct SpeechPage: View {
    let text: String
    var pose: MascotPose = .talk
    var rays = false

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                SpeechBubble(text: text, tail: .bottom)
                    .padding(.horizontal, Theme.Spacing.gutter)
                ZStack {
                    if rays {
                        RayBurst()
                    }
                    Mascot(pose: pose, size: Theme.Size.mascotLarge, breathes: true)
                }
            }
            .padding(.vertical, Theme.Spacing.lg)
            .frame(maxWidth: .infinity)
        }
        .defaultScrollAnchor(.center, for: .alignment)
        .scrollIndicators(.hidden)
    }
}
