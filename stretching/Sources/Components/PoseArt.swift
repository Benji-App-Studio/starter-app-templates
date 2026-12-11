import SwiftUI

/// One of Noa's illustrations on a soft plum stage. Decorative unless a label is given.
struct PoseArt: View {
    let art: String
    var label: String?
    var stage: Color = Theme.accentSoft
    var radius: CGFloat = Theme.Radius.card
    var padding: CGFloat = Theme.Spacing.sm

    var body: some View {
        Image(art)
            .resizable()
            .scaledToFit()
            .padding(padding)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(stage, in: .rect(cornerRadius: radius))
            .accessibilityHidden(label == nil)
            .accessibilityLabel(label ?? "")
    }
}
