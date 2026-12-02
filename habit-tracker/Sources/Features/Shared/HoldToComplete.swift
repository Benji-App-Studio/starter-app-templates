import SwiftUI

/// The signature interaction. Press and hold for 0.6 s: the ring fills with three haptic ticks that
/// rise in strength, then the habit commits with a success haptic. Letting go early drains the ring
/// back smoothly. Holding a done habit drains the full ring and undoes it. A plain tap opens the habit.
///
/// Built from `onLongPressGesture(minimumDuration:maximumDistance:perform:onPressingChanged:)`: pressing
/// starts a linear fill animation and a cancellable task that fires the ticks; release before the
/// minimum duration retargets the fill to zero from wherever it is. A `committed` flag keeps the
/// release that follows a commit from draining the ring or counting as a tap. With Reduce Motion the
/// ring does not animate; the surface dims while held and the commit is instant.
///
/// Without the gesture: VoiceOver, Switch Control, Voice Control and Full Keyboard Access activate
/// the surface's default action, which marks the habit done (or undoes it). Opening the habit is a
/// named action, so nobody needs to hold anything to check off a day.
struct HoldToComplete<Content: View>: View {
    let isDone: Bool
    let accessibilityLabel: String
    let onToggle: () -> Void
    var onOpen: (() -> Void)?
    @ViewBuilder let content: (HoldState) -> Content

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var progress = 0.0
    @State private var isPressing = false
    @State private var committed = false
    @State private var tickTask: Task<Void, Never>?
    @State private var tick = 0
    @State private var commits = 0

    var body: some View {
        content(HoldState(fill: isDone ? 1 - progress : progress, isPressing: isPressing))
            .opacity(reduceMotion && isPressing ? Theme.Opacity.held : 1)
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
            .onTapGesture(perform: tapped)
            .onLongPressGesture(
                minimumDuration: Motion.holdDuration,
                maximumDistance: Motion.holdSlop,
                perform: commit,
                onPressingChanged: pressingChanged
            )
            .sensoryFeedback(trigger: tick) { _, new in
                switch new {
                case 1: .impact(weight: .light)
                case 2: .impact(weight: .medium)
                case 3: .impact(weight: .heavy)
                default: nil
                }
            }
            .sensoryFeedback(.success, trigger: commits)
            .accessibilityElement(children: .combine)
            .accessibilityLabel(accessibilityLabel)
            .accessibilityAddTraits(.isButton)
            .accessibilityAddTraits(isDone ? .isSelected : [])
            .accessibilityHint(hint)
            .accessibilityAction(.default, toggleNow)
            .accessibilityActions {
                if let onOpen {
                    Button("Open habit", action: onOpen)
                }
            }
    }

    private var hint: String {
        let toggle = isDone ? "Undoes today's check-off." : "Marks it done for today."
        return onOpen == nil ? toggle : "\(toggle) Open habit is in the actions."
    }

    private func pressingChanged(_ pressing: Bool) {
        if pressing {
            committed = false
            tick = 0
            withAnimation(Motion.quick) { isPressing = true }
            guard !reduceMotion else { return }
            withAnimation(Motion.holdFill) { progress = 1 }
            startTicks()
        } else {
            withAnimation(Motion.quick) { isPressing = false }
            tickTask?.cancel()
            guard !committed else { return }
            withAnimation(reduceMotion ? nil : Motion.drain) { progress = 0 }
        }
    }

    private func startTicks() {
        tickTask?.cancel()
        tickTask = Task {
            var elapsed = 0.0
            for (index, fraction) in Motion.holdTicks.enumerated() {
                let at = fraction * Motion.holdDuration
                try? await Task.sleep(for: .seconds(at - elapsed))
                if Task.isCancelled { return }
                elapsed = at
                tick = index + 1
            }
        }
    }

    /// The hold reached its full length.
    private func commit() {
        committed = true
        tickTask?.cancel()
        toggleNow()
    }

    private func toggleNow() {
        commits += 1
        // The ring reads the same before and after (full), so resetting progress with the toggle never flashes it.
        withAnimation(reduceMotion ? nil : Motion.step) {
            progress = 0
            onToggle()
        }
    }

    private func tapped() {
        if committed {
            committed = false
            return
        }
        onOpen?()
    }
}
