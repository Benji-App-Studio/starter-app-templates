import SwiftUI

/// "Choose your theme" — applies at once.
struct ThemeStep: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize
    let onContinue: () -> Void

    /// Three across, or one per row at accessibility sizes so each name fits whole.
    private var cardLayout: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: Theme.Spacing.sm))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                MascotBubble(text: "Choose your theme", art: .nimbusPoint)
                cardLayout {
                    ForEach(Appearance.allCases) { appearance in
                        ThemeCard(appearance: appearance, isSelected: model.appearance == appearance) {
                            model.appearance = appearance
                        }
                    }
                }
                Text("You can change it any time in Settings.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .footerButton("Continue", action: onContinue)
        .sensoryFeedback(.selection, trigger: model.appearance)
    }
}
