import SwiftUI

/// "Choose your theme" — applies at once.
struct ThemeStep: View {
    @Environment(AppModel.self) private var model
    let onContinue: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                MascotBubble(text: "Choose your theme", art: .nimbusPoint)
                HStack(spacing: Theme.Spacing.sm) {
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
