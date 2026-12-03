import SwiftUI

/// The sprig and two lines of script: "Welcome to" and the app name in rose.
struct WelcomeStep: View {
    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Image(decorative: "Sprig")
                .resizable()
                .scaledToFit()
                .frame(height: Theme.Size.sprig)
                .accessibilityHidden(true)
            VStack(spacing: 0) {
                ScriptTitle("Welcome to", font: Theme.Typeface.scriptHero)
                ScriptTitle(AppConfig.name, font: Theme.Typeface.scriptHero, color: Theme.accent)
            }
            .accessibilityElement(children: .combine)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
