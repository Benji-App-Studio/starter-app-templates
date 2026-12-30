import SwiftUI

/// What `PrivacyWindow` shows: the passcode screen when the app is locked, or a plain cover while
/// the app is only in the background switcher, so the journal never shows in its picture.
struct PrivacyShield: View {
    @Environment(PasscodeStore.self) private var passcode
    @Environment(AppModel.self) private var model

    var body: some View {
        ZStack {
            Theme.paper.ignoresSafeArea()
            if passcode.isLocked {
                PasscodeLockView()
                    .transition(.opacity)
            } else {
                Image("pip-rest")
                    .resizable()
                    .scaledToFit()
                    .frame(height: Theme.Size.lockPip)
                    .accessibilityHidden(true)
            }
        }
        .preferredColorScheme(model.appearance.colorScheme)
        .tint(Theme.accent)
    }
}
