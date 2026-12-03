import SwiftUI

/// A cream bubble with the pet's words. New text types on letter by letter; with Reduce Motion it
/// appears at once. VoiceOver always reads the whole line.
struct SpeechBubble: View {
    let text: String
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = 0

    var body: some View {
        // The full text sizes the bubble, so it never grows while typing.
        Text(text)
            .font(Theme.Typeface.label)
            .multilineTextAlignment(.center)
            .foregroundStyle(.clear)
            .overlay {
                Text(String(text.prefix(shown)))
                    .font(Theme.Typeface.label)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Theme.ink)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .background(Capsule().fill(Theme.cream))
            .overlay(Capsule().strokeBorder(Theme.ink, lineWidth: Theme.Stroke.thin))
            .accessibilityElement()
            .accessibilityLabel(text)
            .task(id: text) { await type() }
    }

    private func type() async {
        if reduceMotion {
            shown = text.count
            return
        }
        shown = 0
        for index in 1...max(text.count, 1) {
            try? await Task.sleep(for: Motion.typeInterval)
            if Task.isCancelled { return }
            shown = index
        }
    }
}
