import SwiftUI

/// "Choose your theme": the app changes behind cloud.
struct ThemeStep: View {
    @Environment(AppModel.self) private var model
    @Environment(CloudCurtain.self) private var curtain
    @State private var choice = Appearance.system
    let onContinue: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                MascotBubble(text: "Choose your theme", art: .nimbusPoint)
                AdaptiveStack {
                    ForEach(Appearance.allCases) { appearance in
                        ThemeCard(appearance: appearance, isSelected: choice == appearance) {
                            choose(appearance)
                        }
                    }
                }
                .gust(1)
                Text("You can change it any time in Settings.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .gust(2)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .footerButton("Continue", action: onContinue)
        .sensoryFeedback(.selection, trigger: choice)
        .onAppear { choice = model.appearance }
    }

    private func choose(_ appearance: Appearance) {
        guard appearance != choice else { return }
        choice = appearance
        curtain.change { model.appearance = appearance }
    }
}
