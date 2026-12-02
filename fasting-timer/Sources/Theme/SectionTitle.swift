import SwiftUI

/// A group's name in History and Settings, in Sora SemiBold and sentence case.
struct SectionTitle: View {
    let title: String

    var body: some View {
        Text(title)
            .font(Theme.Typeface.label)
            .foregroundStyle(Theme.ink)
            .lineLimit(1)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}
