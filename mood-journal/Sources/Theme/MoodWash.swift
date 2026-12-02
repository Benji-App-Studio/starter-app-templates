import SwiftUI

/// The screen's faint wash of the current mood. Every mood has its own layer and only the current
/// one is opaque, so a change is a true crossfade (0.45 s, `Motion.wash`) rather than a hue sweep
/// through the moods in between. No mood shows the plain paper.
struct MoodWash: View {
    let mood: Mood?

    var body: some View {
        ZStack {
            Theme.paper
            ForEach(Mood.allCases) { layer in
                Theme.wash(layer)
                    .opacity(layer == mood ? 1 : 0)
            }
        }
        .animation(Motion.wash, value: mood)
        .accessibilityHidden(true)
    }
}
