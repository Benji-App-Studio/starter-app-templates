import SwiftUI

/// The profile photo in a circle, or the first letter of the name on a soft fill.
struct AvatarView: View {
    let photo: Data?
    let name: String
    var size: CGFloat = Theme.Size.avatar

    var body: some View {
        ZStack {
            if let photo, let image = UIImage(data: photo) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Theme.Tint.sun
                Text(name.first.map { String($0).uppercased() } ?? "")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.Tint.sunInk)
                if name.isEmpty {
                    Image(systemName: "person.fill")
                        .font(.system(size: size * 0.4))
                        .foregroundStyle(Theme.Tint.sunInk)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(.circle)
        .accessibilityHidden(true)
    }
}
