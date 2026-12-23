import SwiftUI

/// Six free themes to start with, three to a row near the bottom of the page. The pick is the
/// feed's theme from the first card.
struct ThemeStep: View {
    let step: OnboardingStep
    @Environment(FeedSettings.self) private var settings

    private let columns = Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xs + 1), count: 3)

    var body: some View {
        HeadingAndBody(title: step.title, subtitle: step.subtitle) {
            LazyVGrid(columns: columns, spacing: Theme.Spacing.xs + 1) {
                ForEach(ThemeCatalog.starters) { theme in
                    ThemeTile(theme: theme, isSelected: settings.themeChoice == .theme(theme.id)) {
                        settings.choose(.theme(theme.id))
                    }
                }
            }
        }
        .sensoryFeedback(.selection, trigger: settings.state.themeChoice)
    }
}
