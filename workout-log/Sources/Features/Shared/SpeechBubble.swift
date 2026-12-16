import SwiftUI

/// The mascot's speech bubble: an outlined, unfilled rounded box with a small tail toward the mascot.
struct SpeechBubble: View {
    let text: String
    /// The tail sits on the leading edge (mascot on the left) or the bottom (mascot below).
    var tail: Edge = .leading

    var body: some View {
        Text(text)
            .font(Theme.Typeface.bubble)
            .foregroundStyle(Theme.ink)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.md)
            .frame(maxWidth: .infinity)
            .background(Theme.background, in: .rect(cornerRadius: Theme.Radius.hero))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.hero)
                    .strokeBorder(Theme.hairline, lineWidth: Theme.Size.selectBorder)
            }
            .overlay(alignment: tail == .leading ? .leading : .bottom) {
                BubbleTail()
                    .fill(Theme.background)
                    .stroke(Theme.hairline, lineWidth: Theme.Size.selectBorder)
                    .frame(width: Theme.Spacing.sm, height: Theme.Spacing.md)
                    .rotationEffect(tail == .leading ? .zero : .degrees(-90))
                    .offset(x: tail == .leading ? -Theme.Spacing.sm + Theme.Size.selectBorder : 0,
                            y: tail == .leading ? 0 : Theme.Spacing.md - 2)
                    .accessibilityHidden(true)
            }
    }
}
