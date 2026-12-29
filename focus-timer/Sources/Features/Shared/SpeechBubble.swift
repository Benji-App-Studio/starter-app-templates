import SwiftUI

/// A soft cream bubble with the pet's words, one width for every line. New words type on. `plain`
/// drops the bubble and sets the words straight on the dimmed room, for a running session.
struct SpeechBubble: View {
    let text: String
    var plain = false

    var body: some View {
        TypedText(text: text, tint: plain ? Theme.onColor : Theme.ink)
            .font(Theme.Typeface.label)
            .multilineTextAlignment(.center)
            .padding(.horizontal, Theme.Spacing.lg)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minWidth: Theme.Size.bubble)
            .background(Capsule().fill(plain ? .clear : Theme.bubble))
            .animation(Motion.tint, value: plain)
    }
}
