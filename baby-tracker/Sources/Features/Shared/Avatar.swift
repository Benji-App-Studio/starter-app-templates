import SwiftUI

/// A round initial for a baby, or the tea cup for the parent's own profile.
struct Avatar: View {
    let profile: Profile
    var size: CGFloat = 44

    var body: some View {
        face
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }

    private var face: some View {
        GeometryReader { proxy in
            let side = proxy.size.width
            ZStack {
                Circle().fill(profile.isParent ? Theme.Tint.routine : Theme.Tint.firsts)
                switch profile {
                case .baby(let baby):
                    Text(baby.initial)
                        .font(.system(size: side * 0.44, weight: .regular, design: .serif))
                        .foregroundStyle(Theme.ink)
                case .parent:
                    ArtIcon(name: "icon-tea", size: side * 0.66)
                }
            }
        }
    }
}
