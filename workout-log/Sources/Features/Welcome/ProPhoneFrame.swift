import SwiftUI

/// A simple phone drawing for the Pro tour: a rounded screen with a thick bezel holding a slice of
/// the feature.
struct ProPhoneFrame<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            content
        }
        // A picture of the app, not text to read.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .padding(Theme.Spacing.md)
        .frame(maxWidth: Theme.Size.proPhoneWidth)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Size.proPhoneRadius))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Size.proPhoneRadius)
                .strokeBorder(Theme.raised, lineWidth: Theme.Size.proPhoneBezel)
        }
    }
}
