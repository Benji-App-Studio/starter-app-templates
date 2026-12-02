import SwiftUI

/// The small arrow on rows that leave the app (a web page, Mail).
struct OutboundMark: View {
    var body: some View {
        Image(systemName: "arrow.up.right")
            .font(Theme.Typeface.caption.weight(.semibold))
            .foregroundStyle(Theme.muted)
            .accessibilityHidden(true)
    }
}
