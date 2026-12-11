import SwiftUI

/// How to add the widgets, with the steps written out. iOS adds widgets from the Home Screen
/// and Lock Screen themselves, so the app can only show the way.
struct WidgetsHelpView: View {
    private let sample = AffirmationLibrary.line(id: "self-love-001")?.text ?? "I am on my own side."

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.section) {
                WidgetGuideCard(guide: .homeScreen, screen: .home, line: sample)
                WidgetGuideCard(guide: .lockScreen, screen: .lock, line: "Your affirmation")
                Text("Touch and hold a widget, then choose Edit Widget to pick its topic and color.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .background(Theme.background)
        .navigationTitle("Widgets")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct WidgetGuideCard: View {
    let guide: WidgetGuide
    let screen: WidgetMock.Screen
    let line: String

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            StepHeading(title: guide.title, subtitle: "")
            WidgetMock(screen: screen, line: line)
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
}
