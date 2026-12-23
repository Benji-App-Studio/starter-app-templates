import SwiftUI

/// A fixed art height that gives way to the text at accessibility sizes, so the copy stays near the top.
struct ArtHeight: ViewModifier {
    let regular: CGFloat
    @Environment(\.dynamicTypeSize) private var typeSize

    func body(content: Content) -> some View {
        content.frame(height: typeSize.isAccessibilitySize ? min(regular, 140) : regular)
    }
}

extension View {
    func artHeight(_ regular: CGFloat) -> some View {
        modifier(ArtHeight(regular: regular))
    }
}
