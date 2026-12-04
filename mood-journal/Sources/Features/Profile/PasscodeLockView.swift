import SwiftUI

/// The lock screen shown on launch and on return when a passcode is set.
struct PasscodeLockView: View {
    @Environment(PasscodeStore.self) private var passcode
    @State private var digits = ""
    @State private var wrong = 0

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer()
            Image("pip-rest")
                .resizable()
                .scaledToFit()
                .frame(height: 120)
                .accessibilityHidden(true)
            Text("Enter Passcode")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
            PasscodeDots(filled: digits.count)
                .offset(x: wrong % 2 == 0 ? 0 : 10)
            Spacer()
            KeypadView(type: type) { if !digits.isEmpty { digits.removeLast() } }
                .padding(.bottom, Theme.Spacing.lg)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.paper.ignoresSafeArea())
        .animation(Motion.quick, value: wrong)
        .sensoryFeedback(.error, trigger: wrong)
        .accessibilityAddTraits(.isModal)
    }

    private func type(_ key: String) {
        guard digits.count < PasscodeStore.length else { return }
        digits += key
        guard digits.count == PasscodeStore.length else { return }
        if passcode.verify(digits) {
            passcode.isLocked = false
        } else {
            wrong += 1
        }
        digits = ""
    }
}
