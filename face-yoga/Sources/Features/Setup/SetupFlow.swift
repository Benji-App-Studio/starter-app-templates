import SwiftUI

/// The two pages after the paywall, as in the reference: the notification page, then a page that
/// stands where the reference asks for tracking. This app tracks nothing, so that page says where
/// the data lives instead and shows no system prompt.
struct SetupFlow: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showsPrivacy = false

    var body: some View {
        ZStack {
            if showsPrivacy {
                PrivacyStep { model.setupDone = true }
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            } else {
                NotificationStep { showsPrivacy = true }
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
        }
        .padding(.top, Theme.Size.tapTarget)
        .animation(Motion.screen, value: showsPrivacy)
        .background(Theme.background.ignoresSafeArea())
        // Lives here, not on the notification page, which leaves the moment the reminder is on.
        .sensoryFeedback(.success, trigger: model.reminderOn) { old, new in !old && new }
    }
}
