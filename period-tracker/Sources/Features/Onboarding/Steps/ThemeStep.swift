import SwiftUI

/// "Let's style your home screen": a carousel of Today previews, one per theme. The picked one has
/// a pink border and a check.
struct ThemeStep: View {
    let onNext: () -> Void
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        StepScaffold(primaryTitle: "Next", onPrimary: onNext) {
            VStack(spacing: Theme.Spacing.lg) {
                StepTitle(title: "Let's style your home screen", subtitle: "Choose your theme")
                ScrollView(.horizontal) {
                    HStack(spacing: Theme.Spacing.md) {
                        ForEach(HomeTheme.allCases) { theme in
                            Button {
                                model.homeTheme = theme
                            } label: {
                                ThemePreview(theme: theme, isSelected: model.homeTheme == theme)
                            }
                            .buttonStyle(PressStyle())
                            .accessibilityLabel(theme.title)
                            .accessibilityAddTraits(model.homeTheme == theme ? .isSelected : [])
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.vertical, Theme.Spacing.xs)
                }
                .scrollIndicators(.hidden)
                .padding(.horizontal, -Theme.Spacing.gutter)
                Text("More options in Settings")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
            }
        }
        .sensoryFeedback(.selection, trigger: model.homeTheme)
    }
}
