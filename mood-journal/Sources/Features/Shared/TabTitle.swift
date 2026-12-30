import SwiftUI

/// A tab's centred serif title, the same on every tab that hides the navigation bar.
struct TabTitle: View {
    let title: String

    init(_ title: String) { self.title = title }

    var body: some View {
        Text(title)
            .font(Theme.Typeface.heading)
            .foregroundStyle(Theme.ink)
            .lineLimit(1)
            .fixedSize()
            .dynamicTypeSize(...Theme.Size.headerType)
            .frame(minHeight: Theme.Size.tapTarget)
            .accessibilityAddTraits(.isHeader)
    }
}
