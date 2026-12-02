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
            .buttonStyle(DiscButtonStyle(diameter: Theme.Size.roundButton))
    }
}
