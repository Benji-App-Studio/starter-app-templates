import SwiftUI

/// A round initial for a baby, or the tea cup for the parent's own profile.
struct Avatar: View {
    let profile: Profile
    var size: CGFloat = 44

    var body: some View {
        ZStack {
            Circle().fill(profile.isParent ? Theme.Tint.routine : Theme.Tint.firsts)
            switch profile {
            case .baby(let baby):
                Text(baby.initial)
                    .font(.system(size: size * 0.42, weight: .semibold, design: .serif))
                    .foregroundStyle(Theme.ink)
            case .parent:
                ArtIcon(name: "icon-tea", size: size * 0.66)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
