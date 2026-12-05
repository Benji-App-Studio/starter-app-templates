import SwiftUI

/// The small caps label above a block ("COLLECTIONS", "READING SESSIONS").
struct SectionLabel: View {
    let title: String

    var body: some View {
        Text(title.uppercased())
            .font(Theme.Typeface.label)
            .kerning(0.6)
            .foregroundStyle(Theme.muted)
            .accessibilityAddTraits(.isHeader)
    }
}
