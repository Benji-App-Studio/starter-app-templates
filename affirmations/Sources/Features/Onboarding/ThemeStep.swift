import SwiftUI

/// Six free themes to start with. The pick is the feed's theme from the first card.
struct ThemeStep: View {
    let step: OnboardingStep
    @Environment(FeedSettings.self) private var settings

    private let columns = Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm), count: 3)

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.section) {
                StepHeading(title: step.title, subtitle: step.subtitle)
                LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                    ForEach(ThemeCatalog.starters) { theme in
                        ThemeTile(theme: theme, isSelected: settings.themeChoice == .theme(theme.id)) {
                            settings.choose(.theme(theme.id))
                        }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
        .sensoryFeedback(.selection, trigger: settings.state.themeChoice)
    }
}
