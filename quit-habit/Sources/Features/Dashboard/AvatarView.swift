import SwiftUI

/// The person's character on its background, with an accessory on top or at the neck.
struct AvatarView: View {
    let style: AvatarStyle
    let size: CGFloat

    var body: some View {
        ZStack {
            Circle().fill(style.background.color)
            style.character.art.image
                .resizable()
                .scaledToFit()
                .padding(size * 0.14)
            if let art = style.accessory.art {
                art.image
                    .resizable()
                    .scaledToFit()
                    .frame(width: size * 0.5)
                    .frame(maxHeight: .infinity, alignment: style.accessory.sitsOnTop ? .top : .bottom)
                    .offset(y: style.accessory.sitsOnTop ? -size * 0.12 : -size * 0.02)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
