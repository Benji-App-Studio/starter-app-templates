import SwiftData
import SwiftUI

/// The lock screen shown on launch and on return when a passcode is set. A forgotten passcode has
/// one way out: erase the journal and start again, because nothing leaves this device.
struct PasscodeLockView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(AppModel.self) private var model
    @Environment(PasscodeStore.self) private var passcode
    @Environment(ProfileStore.self) private var profile
    @Environment(FeelingStore.self) private var feelings
    @Environment(ReminderStore.self) private var reminders
    @State private var digits = ""
    @State private var wrong = 0
    @State private var confirmsErase = false

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Spacer(minLength: 0)
            Image("pip-rest")
                .resizable()
                .scaledToFit()
                .frame(maxHeight: Theme.Size.lockPip)
                .accessibilityHidden(true)
            Text("Enter Passcode")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            PasscodeDots(filled: digits.count)
                .shake(wrong, reduceMotion: reduceMotion)
            Text(wrong > 0 && digits.isEmpty ? "That is not the passcode. Try again." : " ")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.danger)
            Spacer(minLength: 0)
            KeypadView(type: type) { if !digits.isEmpty { digits.removeLast() } }
            QuietButton(title: "Forgot passcode?") { confirmsErase = true }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.xs)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .sensoryFeedback(.error, trigger: wrong)
        .accessibilityAddTraits(.isModal)
        .centeredDialog(isPresented: $confirmsErase, title: "Erase and start again?",
                        message: "A passcode cannot be recovered. Erasing deletes your entries, routine, results, photo and passcode from this device.",
                        actions: [DialogAction(title: "Cancel", role: .cancel),
                                  DialogAction(title: "Erase", role: .destructive) {
                                      model.turnOver {
                                          DataReset.eraseEverything(context: context, model: model, profile: profile,
                                                                    feelings: feelings, passcode: passcode, reminders: reminders)
                                      }
                                  }])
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
