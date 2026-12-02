import SwiftUI

/// A Settings group's title in Bricolage, sentence case, on the same left edge as the screen title.
struct SettingsHeading: View {
    let title: String

    var body: some View {
        Text(title)
            .font(Theme.Typeface.heading)
            .foregroundStyle(Theme.ink)
            .accessibilityAddTraits(.isHeader)
    }
}
