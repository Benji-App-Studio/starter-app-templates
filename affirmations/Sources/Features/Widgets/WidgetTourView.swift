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

struct WidgetGuidePage: View {
    let guide: WidgetGuide
    let screen: WidgetMock.Screen
    let line: String
    /// The numbered steps are shown in Profile; the tour keeps to the picture.
    var showsSteps = false

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                StepHeading(title: guide.title, subtitle: guide.subtitle)
                WidgetMock(screen: screen, line: line)
                if showsSteps {
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        ForEach(Array(guide.steps.enumerated()), id: \.offset) { index, step in
                            Label {
                                Text(step).foregroundStyle(Theme.ink)
                            } icon: {
                                Image(systemName: "\(index + 1).circle.fill").foregroundStyle(Theme.accent)
                            }
                            .font(Theme.Typeface.body)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.section)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
    }
}
