import SwiftUI

/// Small all-caps section title, as in the Home list ("FOLDERS", "DECKS").
struct SectionLabel: View {
    let text: String

    var body: some View {
        Text(text.uppercased())
            .font(Theme.Typeface.micro)
            .tracking(0.6)
            .foregroundStyle(Theme.muted)
            .accessibilityAddTraits(.isHeader)
    }
}
