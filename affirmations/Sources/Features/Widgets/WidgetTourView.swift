import SwiftUI

/// Two pages shown once after the paywall: the Lock Screen widget, then the Home Screen widget.
/// iOS does not let an app add a widget for you, so the pages show where to tap.
struct WidgetTourView: View {
    @Environment(AppModel.self) private var model
    @Environment(FeedSettings.self) private var settings
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var page = 0

    private let sample = AffirmationLibrary.line(id: "self-love-001")?.text ?? "I am on my own side."

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                if page == 0 {
                    WidgetGuidePage(guide: .lockScreen, screen: .lock, line: "Your affirmation")
                        .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                } else {
                    WidgetGuidePage(guide: .homeScreen, screen: .home, line: sample)
                        .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            VStack(spacing: Theme.Spacing.xs) {
                if page == 0 {
                    PrimaryButton(title: "Got it") {
                        withAnimation(Motion.screen) { page = 1 }
                    }
                } else {
                    PrimaryButton(title: "I'll add it now") { finish(remindLater: false) }
                    TextLinkButton(title: "Remind me later") { finish(remindLater: true) }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.md)
        }
        .background(Backdrop())
    }

    private func finish(remindLater: Bool) {
        settings.state.widgetReminder = remindLater
        model.widgetTourDone = true
    }
}
