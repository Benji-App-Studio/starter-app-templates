import SwiftUI
import UIKit

/// The dog's photo in a circle, or Biscuit when no photo is set.
struct DogAvatar: View {
    var size: CGFloat = Theme.Size.avatar

    @Environment(AppModel.self) private var model

    var body: some View {
        Group {
            if let data = model.avatar, let image = UIImage(data: data) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Mascot(pose: .welcome, size: size * 0.9)
                    .frame(width: size, height: size)
                    .background(Theme.accentSoft)
            }
        }
        .frame(width: size, height: size)
        .clipShape(.circle)
        .overlay { Circle().strokeBorder(Theme.surface, lineWidth: Theme.Stroke.selected) }
        .accessibilityHidden(true)
    }
}
