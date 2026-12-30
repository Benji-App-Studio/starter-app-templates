import SwiftUI

/// "Create Your Passcode", then "Confirm Passcode". A mismatch starts over.
struct PasscodeSetupView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(PasscodeStore.self) private var passcode
    @Environment(ToastCenter.self) private var toasts
    @State private var first: String?
    @State private var digits = ""
    @State private var mismatch = false
    @State private var mismatches = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            HStack {
                Spacer()
                QuietButton(title: "Cancel") { dismiss() }
            }
            Spacer()
            Text(first == nil ? "Create Your Passcode" : "Confirm Passcode")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .contentTransition(.opacity)
            Text(mismatch ? "Passcodes didn't match. Try again." : "Four digits to keep your journal private. Pick ones you will remember: they cannot be recovered.")
                .font(Theme.Typeface.callout)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .foregroundStyle(mismatch ? Theme.danger : Theme.secondary)
            PasscodeDots(filled: digits.count)
                .shake(mismatches, reduceMotion: reduceMotion)
            Spacer()
            KeypadView(type: type) { if !digits.isEmpty { digits.removeLast() } }
        }
        .padding(Theme.Spacing.gutter)
        .paperBackground()
        .animation(Motion.quick, value: first)
        .sensoryFeedback(.error, trigger: mismatches)
        .interactiveDismissDisabled()
    }

    private func type(_ key: String) {
        guard digits.count < PasscodeStore.length else { return }
        digits += key
        guard digits.count == PasscodeStore.length else { return }
        if let first {
            if first == digits {
                passcode.set(digits)
                toasts.show("Passcode set")
                dismiss()
            } else {
                mismatch = true
                mismatches += 1
                self.first = nil
                digits = ""
            }
        } else {
            first = digits
            mismatch = false
            digits = ""
        }
    }
}
