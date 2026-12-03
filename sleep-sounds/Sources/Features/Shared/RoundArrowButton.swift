import SwiftUI

/// The white round arrow that moves an info page on. A 64 pt disc, the whole disc the target.
struct RoundArrowButton: View {
    var title = "Continue"
    let action: () -> Void

    var body: some View {
        Button(title, systemImage: "arrow.right", action: action)
            .labelStyle(.iconOnly)
            .font(.title2.weight(.semibold))
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .buttonStyle(DiscButtonStyle(diameter: Theme.Size.arrowButton, fill: Theme.onSky, foreground: Theme.skyTop))
    }
}
