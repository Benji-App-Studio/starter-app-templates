import SwiftUI

/// The signature action: press and hold to start a fast. A small ring fills under the finger in
/// 0.8 s; the fast starts with a success haptic. Lift early and the ring drains back and nothing
/// happens, so a fast is never started by accident. Until the first fast has started, a short tap
/// swaps the label for a quiet hint for a moment, in the label's own space. VoiceOver and Switch
/// Control get a plain default action that starts the fast at once.
struct HoldButton: View {
    let title: String
    /// Used when the full title would not fit on one line at large text sizes.
    let shortTitle: String
    /// What the action does, for VoiceOver and Voice Control ("Start a 16-hour fast").
    let accessibilityTitle: String
    let showsHint: Bool
    let onCommit: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var fill: Double = 0
    @State private var isHolding = false
    @State private var committed = false
    @State private var commits = 0
    @State private var hinting = false

    private static let hintDuration = Duration.seconds(2.5)

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            HoldDial(fill: fill, crossfades: reduceMotion)
            HoldButtonLabel(
                title: isHolding ? "Keep holding" : (hinting ? "Hold until the ring fills" : title),
                shortTitle: isHolding ? "Keep holding" : (hinting ? "Keep holding" : shortTitle)
            )
            .animation(Motion.quick, value: isHolding)
            .animation(Motion.quick, value: hinting)
        }
        .padding(.horizontal, Theme.Spacing.xl)
        .frame(maxWidth: .infinity)
        .frame(height: Theme.Size.primaryButton)
        .contentShape(.capsule)
        .glassEffect(.regular.interactive(), in: .capsule)
        .onLongPressGesture(minimumDuration: Motion.holdDuration, maximumDistance: Theme.Spacing.xl, perform: commit, onPressingChanged: pressingChanged)
        .sensoryFeedback(.success, trigger: commits)
        .task(id: hinting) { await endHint() }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityTitle)
        .accessibilityHint("Starts the timer now.")
        .accessibilityInputLabels([accessibilityTitle, "Start fast", "Start"])
        .accessibilityAddTraits(.isButton)
        .accessibilityAction(.default, commit)
    }

    private func pressingChanged(_ pressing: Bool) {
        isHolding = pressing
        if pressing {
            committed = false
            hinting = false
            withAnimation(Motion.holdFill) { fill = 1 }
        } else if committed {
            // The fast has started; reset quietly in case the button stays on screen.
            var transaction = Transaction()
            transaction.disablesAnimations = true
            withTransaction(transaction) { fill = 0 }
        } else {
            withAnimation(Motion.holdDrain) { fill = 0 }
            if showsHint { hinting = true }
        }
    }

    private func commit() {
        guard !committed else { return }
        committed = true
        hinting = false
        commits += 1
        onCommit()
    }

    private func endHint() async {
        guard hinting else { return }
        try? await Task.sleep(for: Self.hintDuration)
        guard !Task.isCancelled else { return }
        hinting = false
    }
}
