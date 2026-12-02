import SwiftUI

struct SectionTitleText: View {
    let title: String

    var body: some View {
        Text(title)
            .font(Theme.Typeface.title)
            .foregroundStyle(Theme.ink)
            .accessibilityAddTraits(.isHeader)
    }
}
