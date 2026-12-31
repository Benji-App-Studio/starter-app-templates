import SwiftUI

/// An info page: Kip in the middle on soft rays, saying one line from a bubble above. Use a pose that
/// shows all of him; the ones cut at the waist float at this size.
struct SpeechPage: View {
    let text: String
    let pose: MascotPose

    var body: some View {
        FilledPage {
            VStack(spacing: Theme.Spacing.xl) {
                SpeechBubble(text: text, tail: .bottom)
                    .racked(1)
                Mascot(pose: pose, size: Theme.Size.mascotHero)
                    .background { RayBurst() }
                    .racked()
            }
        }
    }
}
