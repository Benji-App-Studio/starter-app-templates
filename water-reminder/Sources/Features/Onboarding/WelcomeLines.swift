import SwiftUI

/// What the app does, three plain lines under the welcome.
struct WelcomeLines: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            ForEach(OnboardingConfig.welcomeLines) { line in
                PlainLine(symbol: line.symbol, text: line.text)
            }
        }
    }
}
