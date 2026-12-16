import SwiftUI

/// The white round arrow that moves an info page on: a 60 pt disc inside a faint halo. The whole
/// halo takes the tap.
struct RoundArrowButton: View {
    var title = "Continue"
    let action: () -> Void

    var body: some View {
        Button(title, systemImage: "arrow.right", action: action)
            .labelStyle(.iconOnly)
            .font(.title3.weight(.semibold))
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .buttonStyle(DiscButtonStyle(diameter: Theme.Size.arrowButton, fill: Theme.onSky, foreground: Theme.skyTop))
            .frame(width: Theme.Size.arrowHalo, height: Theme.Size.arrowHalo)
            .background(Theme.onSky.opacity(0.07), in: .circle)
            .overlay { Circle().strokeBorder(Theme.onSky.opacity(0.06), lineWidth: Theme.Stroke.hairline) }
    }
}
