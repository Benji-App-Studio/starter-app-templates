import SwiftUI

/// "Create Your Passcode", then "Confirm Passcode". A mismatch starts over.
struct PasscodeSetupView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(PasscodeStore.self) private var passcode
    @Environment(ToastCenter.self) private var toasts
    @State private var first: String?
    @State private var digits = ""
    @State private var mismatch = false
    @State private var shake = 0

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
            Text(mismatch ? "Passcodes didn't match. Try again." : "Four digits to keep your journal private.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(mismatch ? Theme.danger : Theme.secondary)
            PasscodeDots(filled: digits.count)
                .offset(x: shake % 2 == 0 ? 0 : 10)
            Spacer()
            KeypadView(type: type) { if !digits.isEmpty { digits.removeLast() } }
        }
        .padding(Theme.Spacing.gutter)
        .paperBackground()
        .animation(Motion.quick, value: shake)
        .sensoryFeedback(.error, trigger: shake)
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
                shake += 1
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
