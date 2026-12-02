import SwiftUI

/// The small arrow on rows that leave the app: a web page, mail, the App Store's subscriptions.
struct OutboundMark: View {
    var body: some View {
        Image(systemName: "arrow.up.right")
            .font(Theme.Typeface.caption)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .foregroundStyle(Theme.muted)
            .accessibilityHidden(true)
    }
}
