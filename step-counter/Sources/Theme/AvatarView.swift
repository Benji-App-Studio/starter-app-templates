import SwiftUI

/// The profile's initial on its color.
struct AvatarView: View {
    let initial: String
    let tint: Color
    var size: CGFloat = Theme.Size.avatar

    var body: some View {
        Text(initial)
            .font(.system(size: size * 0.42, weight: .bold, design: .rounded))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(tint, in: .circle)
            .accessibilityHidden(true)
    }
}
