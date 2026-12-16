import SwiftUI

/// One of Ebbly's small glass icons (moon, sun, lungs...), drawn at a fixed square size.
struct IconImage: View {
    let name: String
    var size: CGFloat = Theme.Size.icon

    var body: some View {
        Image(decorative: name)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}
