import SwiftUI

/// The hold button's words: the full title when it fits on one line, the short one at large text
/// sizes, so the label never truncates inside the fixed-height button.
struct HoldButtonLabel: View {
    let title: String
    let shortTitle: String

    var body: some View {
        ViewThatFits(in: .horizontal) {
            label(title)
            label(shortTitle)
                .minimumScaleFactor(0.8)
        }
    }

    private func label(_ text: String) -> some View {
        Text(text)
            .font(Theme.Typeface.headline)
            .foregroundStyle(Theme.ink)
            .lineLimit(1)
            .contentTransition(.opacity)
    }
}
