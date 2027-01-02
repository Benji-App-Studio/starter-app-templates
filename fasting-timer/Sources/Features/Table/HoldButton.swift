import SwiftUI

/// "Hold to light": the match comes to the wick while a finger rests on the button. VoiceOver and Reduce Motion light it
/// with one tap.
struct HoldButton: View {
    let needsHold: Bool
    let onNear: (Bool) -> Void
    let onLit: () -> Void
    @State private var isHolding = false
    @State private var hint = 0
    @State private var fill = 0.0
    @State private var work: Task<Void, Never>?
    private let length = 1.0

    var body: some View {
        Text(hint > 0 && !isHolding ? "Keep your finger on it" : isHolding ? "Hold" : "Hold to light")
            .font(Theme.Typeface.button)
            .contentTransition(.interpolate)
            .foregroundStyle(Theme.onAccent)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.button)
            .background {
                ZStack(alignment: .leading) {
                    Theme.accent
                    GeometryReader { box in
                        // It fills with honey, as long as the match needs.
                        Theme.honey.frame(width: box.size.width * fill)
                    }
                }
                .clipShape(.capsule)
            }
            .scaleEffect(isHolding && needsHold ? 0.97 : 1)
            .contentShape(.capsule)
            .gesture(DragGesture(minimumDistance: 0).onChanged { _ in press() }.onEnded { _ in release() })
            .animation(Motion.press, value: isHolding)
            .animation(Motion.quick, value: hint)
            .sensoryFeedback(.impact(weight: .light), trigger: isHolding) { _, new in new }
            .onDisappear { work?.cancel() }
            .accessibilityElement()
            .accessibilityLabel("Light the candle")
            .accessibilityHint("Starts your fast")
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { onLit() }
    }

    private func press() {
        guard !isHolding else { return }
        isHolding = true
        guard needsHold else { return onLit() }
        onNear(true)
        withAnimation(.easeInOut(duration: length)) { fill = 1 }
        work = Task {
            try? await Task.sleep(for: .seconds(length))
            guard !Task.isCancelled else { return }
            onLit()
        }
    }

    private func release() {
        guard isHolding else { return }
        isHolding = false
        guard needsHold else { return }
        work?.cancel()
        withAnimation(.smooth(duration: 0.3)) { fill = 0 }
        onNear(false)
        hint = 1
        Task {
            try? await Task.sleep(for: .seconds(1.8))
            hint = 0
        }
    }
}
