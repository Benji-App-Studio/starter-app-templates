import SwiftUI

/// The small heading over a group of rows in a sheet.
struct GroupLabel: View {
    let text: String

    init(_ text: String) {
        self.text = text
    }

    var body: some View {
        Text(text)
            .font(Theme.Typeface.caption.weight(.medium))
            .foregroundStyle(Theme.secondary)
            .padding(.horizontal, Theme.Spacing.md)
            .accessibilityAddTraits(.isHeader)
    }
}
