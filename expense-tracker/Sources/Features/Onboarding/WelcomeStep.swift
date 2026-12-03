import SwiftUI

/// The sprig and two lines of script: "Welcome to" and the app name in rose.
struct WelcomeStep: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var settled = false

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Image(decorative: "Sprig")
                .resizable()
                .scaledToFit()
                .frame(height: Theme.Size.sprig)
                .opacity(settled ? 1 : 0)
                .offset(y: settled || reduceMotion ? 0 : Motion.riseDistance)
                .accessibilityHidden(true)
            VStack(spacing: 0) {
                ScriptTitle("Welcome to", font: Theme.Typeface.scriptHero)
                ScriptTitle(AppConfig.name, font: Theme.Typeface.scriptHero, color: Theme.accent)
            }
            .accessibilityElement(children: .combine)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            // The sprig inks itself onto the page once; a plain fade under Reduce Motion.
            withAnimation(Motion.rise) { settled = true }
        }
    }
}
