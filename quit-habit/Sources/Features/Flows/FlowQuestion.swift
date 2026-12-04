import SwiftUI

/// A question heading inside a flow page.
struct FlowQuestion: View {
    let text: String

    var body: some View {
        Text(text)
            .font(Theme.Typeface.title)
            .foregroundStyle(Theme.ink)
            .accessibilityAddTraits(.isHeader)
    }
}
