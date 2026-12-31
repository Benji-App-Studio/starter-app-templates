import SwiftUI

/// A simple phone outline that frames sample app art on the nutrition intro pages.
struct PhoneFrame<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(.horizontal, Theme.Size.phoneBezel + Theme.Spacing.sm)
            .padding(.vertical, Theme.Size.phoneBezel + Theme.Spacing.md)
            .frame(width: Theme.Size.phoneWidth)
            .frame(minHeight: Theme.Size.phoneHeight, alignment: .top)
            .background(Theme.background, in: .rect(cornerRadius: Theme.Size.phoneRadius))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Size.phoneRadius)
                    .strokeBorder(Theme.hairline, lineWidth: Theme.Size.phoneBezel)
            }
            .accessibilityHidden(true)
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }
}
