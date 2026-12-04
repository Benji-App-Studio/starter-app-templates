import SwiftUI

/// The mark on a row that opens another screen.
struct Chevron: View {
    var body: some View {
        Image(systemName: "chevron.right")
            .font(Theme.Typeface.caption.weight(.bold))
            .foregroundStyle(Theme.muted)
            .accessibilityHidden(true)
    }
}
