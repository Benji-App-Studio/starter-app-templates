import SwiftUI

/// A Settings group heading in Manrope, sentence case.
struct SettingsHeading: View {
    let title: String

    var body: some View {
        Text(title)
            .font(Theme.Typeface.heading)
            .foregroundStyle(Theme.ink)
            .accessibilityAddTraits(.isHeader)
    }
}
