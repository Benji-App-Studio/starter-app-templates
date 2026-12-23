import SwiftUI

/// Your initial in a plum circle, or a person symbol before you add a name.
struct UserAvatar: View {
    var size: CGFloat = Theme.Size.avatar
    @Environment(AppModel.self) private var model

    var body: some View {
        ZStack {
            Circle().fill(Theme.accent)
            if model.initials.isEmpty {
                Image(systemName: "person.fill")
                    .font(.system(size: size * 0.45, weight: .semibold))
            } else {
                Text(model.initials)
                    .font(.system(size: size * 0.45, weight: .bold, design: .rounded))
            }
        }
        .foregroundStyle(Theme.onAccent)
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
