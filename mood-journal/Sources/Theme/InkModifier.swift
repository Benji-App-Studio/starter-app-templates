import SwiftUI

/// Text that writes itself in when its page appears.
struct InkModifier: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let characters: Int
    let delay: Double
    @State private var written = false

    func body(content: Content) -> some View {
        content
            .textRenderer(InkRenderer(progress: written || reduceMotion ? 1 : 0))
            .opacity(written || !reduceMotion ? 1 : 0)
            .onAppear {
                guard !written else { return }
                withAnimation(reduceMotion ? Motion.quick : .linear(duration: Motion.ink(characters)).delay(Motion.lead + delay)) {
                    written = true
                }
            }
    }
}

extension View {
    /// Writes this text in, letter by letter, when it appears.
    func ink(_ text: String, delay: Double = 0) -> some View { modifier(InkModifier(characters: text.count, delay: delay)) }
}
