import SwiftUI

/// The mark on a row that opens another screen.
struct Chevron: View {
    var color: Color = Theme.muted

    var body: some View {
        Image(systemName: "chevron.right")
            .font(Theme.Typeface.caption.weight(.bold))
            .foregroundStyle(color)
            .accessibilityHidden(true)
    }
}
