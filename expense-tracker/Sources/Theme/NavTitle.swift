import SwiftUI

/// Uppercase, letter-spaced title used in the top bar of every screen and sheet.
struct NavTitle: View {
    let text: String

    init(_ text: String) {
        self.text = text
    }

    var body: some View {
        Text(text.uppercased())
            .font(Theme.Typeface.nav)
            .tracking(Theme.trackingWide)
            .foregroundStyle(Theme.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .accessibilityAddTraits(.isHeader)
    }
}
