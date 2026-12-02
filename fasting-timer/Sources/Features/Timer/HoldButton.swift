import SwiftUI

/// The signature action: press and hold to start a fast. A small ring fills under the finger in
/// 0.8 s; the fast starts with a success haptic. Lift early and the ring drains back and nothing
/// happens, so a fast is never started by accident. VoiceOver gets a plain default action.
struct HoldButton: View {
    let title: String
    let onCommit: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var fill: Double = 0
    @State private var isHolding = false
    @State private var committed = false
    @State private var commits = 0

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            HoldDial(fill: fill, crossfades: reduceMotion)
            Text(isHolding ? "Keep holding" : title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .contentTransition(.opacity)
                .animation(Motion.quick, value: isHolding)
        }
        .padding(.horizontal, Theme.Spacing.xl)
        .frame(maxWidth: .infinity)
        .frame(height: Theme.Size.primaryButton)
        .contentShape(.capsule)
        .glassEffect(.regular.interactive(), in: .capsule)
        .onLongPressGesture(minimumDuration: Motion.holdDuration, maximumDistance: Theme.Spacing.xl, perform: commit, onPressingChanged: pressingChanged)
        .sensoryFeedback(.success, trigger: commits)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityHint("Press and hold to start.")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction(.default, commit)
    }

    private func pressingChanged(_ pressing: Bool) {
        isHolding = pressing
        if pressing {
            committed = false
            withAnimation(Motion.holdFill) { fill = 1 }
        } else if committed {
            // The fast has started; reset quietly in case the button stays on screen.
            var transaction = Transaction()
            transaction.disablesAnimations = true
            withTransaction(transaction) { fill = 0 }
        } else {
            withAnimation(Motion.holdDrain) { fill = 0 }
        }
    }

    private func commit() {
        guard !committed else { return }
        committed = true
        commits += 1
        onCommit()
    }
}
