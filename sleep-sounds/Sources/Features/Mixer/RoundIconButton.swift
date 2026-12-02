import SwiftUI

/// A quiet round control on the veil: icon only on screen, its title read by VoiceOver.
struct RoundIconButton: View {
    let title: String
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Button(title, systemImage: systemImage, action: action)
            .labelStyle(.iconOnly)
            .font(Theme.Typeface.headline)
            // The disc has a fixed size, so its glyph stops growing at the first accessibility size.
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .buttonStyle(DiscButtonStyle(diameter: Theme.Size.roundButton))
    }
}
