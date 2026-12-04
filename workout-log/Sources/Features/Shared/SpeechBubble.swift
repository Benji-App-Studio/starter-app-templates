import SwiftUI

/// The mascot's speech bubble: an outlined rounded box with a small tail toward the mascot.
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
            .padding(.vertical, Theme.Spacing.sm)
            .frame(maxWidth: .infinity)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.card)
                    .strokeBorder(Theme.hairline, lineWidth: Theme.Line.hairline * 1.5)
            }
            .overlay(alignment: tail == .leading ? .leading : .bottom) {
                BubbleTail()
                    .fill(Theme.surface)
                    .stroke(Theme.hairline, lineWidth: Theme.Line.hairline * 1.5)
                    .frame(width: Theme.Spacing.sm, height: Theme.Spacing.md)
                    .rotationEffect(tail == .leading ? .zero : .degrees(-90))
                    .offset(x: tail == .leading ? -Theme.Spacing.sm + 1 : 0,
                            y: tail == .leading ? 0 : Theme.Spacing.md - 2)
                    .accessibilityHidden(true)
            }
    }
}
