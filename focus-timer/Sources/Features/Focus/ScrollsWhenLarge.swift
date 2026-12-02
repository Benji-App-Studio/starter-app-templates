import SwiftUI

/// The Focus screen fits one phone screen at normal text sizes, with the dial taking what is left.
/// At accessibility sizes the text needs more room than that, so the screen scrolls instead.
struct ScrollsWhenLarge: ViewModifier {
    let isOn: Bool

    func body(content: Content) -> some View {
        if isOn {
            ScrollView {
                content
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)
        } else {
            content
        }
    }
}
