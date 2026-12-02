import SwiftUI

/// A button that commits only after a 1.2 s hold, so a slip never resets from a stray tap. The fill
/// tracks the finger; letting go early drains it and the title asks to keep holding. VoiceOver and
/// Switch Control cannot hold, so their activation asks in a dialog that says what is kept.
struct HoldToConfirm: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    /// What the button says, e.g. "Hold to restart the counter".
    let title: String
    /// What VoiceOver says the button does, e.g. "Restart the counter".
    let spokenTitle: String
    /// The title shown for a moment after an early release.
    let keepHoldingTitle: String
    let confirmTitle: String
    let confirmMessage: String
    let confirmButton: String
    let isBusy: Bool
    let onConfirm: () -> Void

    @State private var fill = 0.0
    @State private var pressedAt: Date?
    @State private var nudges = 0
    @State private var showsNudge = false
    @State private var asks = false

    var body: some View {
        Label(showsNudge ? keepHoldingTitle : title, systemImage: "arrow.counterclockwise")
            .font(Theme.Typeface.button)
            .foregroundStyle(Theme.danger)
            .contentTransition(.opacity)
            .lineLimit(typeSize.isAccessibilitySize ? 2 : 1)
            .minimumScaleFactor(Theme.Scale.label)
            .multilineTextAlignment(.center)
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.xs)
            .frame(maxWidth: .infinity)
            .frame(minHeight: Theme.Size.primaryButton)
            .background {
                ZStack {
                    Theme.dangerWash
                    Theme.dangerFill
                        .scaleEffect(x: reduceMotion ? 1 : fill, anchor: .leading)
                        .opacity(reduceMotion ? fill : 1)
                }
            }
            .clipShape(.rect(cornerRadius: Theme.Radius.control))
            .contentShape(.rect)
            .opacity(isBusy ? Theme.Fade.busy : 1)
            .onLongPressGesture(minimumDuration: Motion.holdDuration, maximumDistance: Theme.Spacing.xl) {
                confirm()
            } onPressingChanged: { pressing in
                track(pressing)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(spokenTitle)
            .accessibilityAddTraits(.isButton)
            .accessibilityHint("Asks before restarting.")
            .accessibilityAction(.default, askToConfirm)
            .disabled(isBusy)
            .animation(Motion.quick, value: showsNudge)
            .task(id: nudges) { await hideNudge() }
            .confirmationDialog(confirmTitle, isPresented: $asks, titleVisibility: .visible) {
                Button(confirmButton, role: .destructive, action: confirm)
            } message: {
                Text(confirmMessage)
            }
    }

    private func track(_ pressing: Bool) {
        if pressing {
            pressedAt = .now
            showsNudge = false
            withAnimation(.linear(duration: Motion.holdDuration)) { fill = 1 }
            return
        }
        let held = pressedAt.map { Date.now.timeIntervalSince($0) } ?? 0
        pressedAt = nil
        guard !isBusy else { return }
        withAnimation(Motion.quick) { fill = 0 }
        // The release after a completed hold lands a few milliseconds early, so only a clearly short
        // press counts as letting go too soon.
        if held < Motion.holdDuration - Motion.holdTolerance {
            showsNudge = true
            nudges += 1
        }
    }

    private func hideNudge() async {
        guard showsNudge else { return }
        try? await Task.sleep(for: Motion.holdNudge)
        guard !Task.isCancelled else { return }
        showsNudge = false
    }

    private func askToConfirm() {
        guard !isBusy else { return }
        asks = true
    }

    private func confirm() {
        guard !isBusy else { return }
        onConfirm()
    }
}
