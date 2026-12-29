import SwiftUI

/// Words that type on letter by letter; with Reduce Motion they appear at once. The whole text is
/// laid out from the start, so nothing grows and no word jumps to the next line. VoiceOver reads it
/// in one piece. Set the font and the alignment from outside.
struct TypedText: View {
    let text: String
    let tint: Color
    /// How long the first letter waits, for words that come in while others fade out.
    var wait: Duration = .zero
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = 0

    var body: some View {
        Text(words)
            .accessibilityLabel(text)
            .task(id: text) { await type() }
    }

    private var words: AttributedString {
        var typed = AttributedString(text.prefix(shown))
        typed.foregroundColor = tint
        var rest = AttributedString(text.dropFirst(shown))
        rest.foregroundColor = .clear
        return typed + rest
    }

    private func type() async {
        if reduceMotion {
            shown = text.count
            return
        }
        shown = 0
        try? await Task.sleep(for: wait)
        for index in 1...max(text.count, 1) {
            try? await Task.sleep(for: Motion.typeInterval)
            if Task.isCancelled { return }
            shown = index
        }
    }
}
