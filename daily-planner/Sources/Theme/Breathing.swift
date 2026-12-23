import SwiftUI

/// Lumi's idle breathe: a slow 2% swell on the onboarding mascot. Off under Reduce Motion.
struct Breathing: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var inhale = false

    func body(content: Content) -> some View {
        content
            .scaleEffect(inhale && !reduceMotion ? 1.02 : 1, anchor: .bottom)
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(Motion.breathe) { inhale = true }
            }
    }
}

extension View {
    func breathing() -> some View { modifier(Breathing()) }
}
