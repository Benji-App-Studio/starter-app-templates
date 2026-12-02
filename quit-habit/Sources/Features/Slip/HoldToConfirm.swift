import SwiftUI

/// A button that commits only after a 1.2 s hold, so a slip never resets from a stray tap. The fill
/// tracks the finger; letting go early drains it and nothing happens. VoiceOver commits directly.
struct HoldToConfirm: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let title: String
    let isBusy: Bool
    let onConfirm: () -> Void
    @State private var fill = 0.0

    var body: some View {
        Label(title, systemImage: "arrow.counterclockwise")
            .font(Theme.Typeface.button)
            .foregroundStyle(Theme.danger)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .padding(.horizontal, Theme.Spacing.md)
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Size.primaryButton)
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
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
            .accessibilityHint("Press and hold to reset")
            .accessibilityAction { confirm() }
            .disabled(isBusy)
    }

    private func track(_ pressing: Bool) {
        if pressing {
            withAnimation(.linear(duration: Motion.holdDuration)) { fill = 1 }
        } else if !isBusy {
            withAnimation(Motion.quick) { fill = 0 }
        }
    }

    private func confirm() {
        guard !isBusy else { return }
        onConfirm()
    }
}
