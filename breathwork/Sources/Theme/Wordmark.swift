import SwiftUI

/// The app's name as a lowercase wordmark, used in the onboarding and Home headers.
struct Wordmark: View {
    var color: Color = Theme.Dusk.ink

    var body: some View {
        Text(AppConfig.name.lowercased())
            .font(Theme.Typeface.wordmark)
            .tracking(0.4)
            .foregroundStyle(color)
            .lineLimit(1)
            .accessibilityLabel(AppConfig.name)
            .accessibilityAddTraits(.isHeader)
    }
}
