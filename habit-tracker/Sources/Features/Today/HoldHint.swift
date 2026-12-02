import SwiftUI

/// A quiet one-line lesson under the board until the first check-off: how the keys work, said once,
/// without a modal. VoiceOver users get the same through each key's default action and hint.
struct HoldHint: View {
    var body: some View {
        Label("Press and hold a tile until its ring closes", systemImage: "hand.tap")
            .labelStyle(ChipLabelStyle())
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.secondary)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityHidden(true)
    }
}
