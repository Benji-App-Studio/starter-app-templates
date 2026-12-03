import SwiftUI

/// The paywall's X: top left, a 44 pt target on a faint disc.
struct SkyCloseButton: View {
    let action: () -> Void

    var body: some View {
        Button("Close", systemImage: "xmark", action: action)
            .labelStyle(.iconOnly)
            .font(Theme.Typeface.callout.weight(.semibold))
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .buttonStyle(DiscButtonStyle(diameter: Theme.Size.tapTarget, fill: Theme.skyCard, foreground: Theme.onSkySecondary))
    }
}
