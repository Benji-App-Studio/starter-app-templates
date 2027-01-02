import SwiftUI

/// The pad you hold down for as long as you breathe out. It lies where the big button was.
struct LongBreathPad: View {
    let measure: LongBreath
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let isDown = measure.step == .out
        return Text(isDown ? "Breathing out" : "Press and hold")
            .font(Theme.Typeface.headline)
            .foregroundStyle(Theme.onAccent)
            .frame(maxWidth: .infinity, minHeight: 96)
            .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.card))
            .scaleEffect(isDown && !reduceMotion ? 0.97 : 1)
            .animation(Motion.quick, value: isDown)
            .contentShape(.rect)
            .gesture(DragGesture(minimumDistance: 0).onChanged { _ in measure.press() }.onEnded { _ in measure.release() })
            .accessibilityElement()
            .accessibilityLabel(isDown ? "Stop" : "Start breathing out")
            .accessibilityHint(isDown ? "Double-tap when you are empty" : "Double-tap to start, and again when you are empty")
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { if measure.step == .out { measure.release() } else { measure.press() } }
            .sensoryFeedback(.impact(weight: .light), trigger: isDown)
    }
}
