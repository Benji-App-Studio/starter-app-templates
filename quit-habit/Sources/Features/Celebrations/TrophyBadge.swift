import SwiftUI

/// A trophy's art in its round, scalloped-feel badge. Greyed out while locked.
struct TrophyBadge: View {
    let art: Art
    var size = Theme.Size.trophy
    var isLocked = false

    var body: some View {
        art.image
            .resizable()
            .scaledToFit()
            .padding(size * 0.16)
            .frame(width: size, height: size)
            .background(Color(light: 0xFFF6DD, dark: 0x2E3766), in: .circle)
            .overlay {
                Circle().strokeBorder(Theme.sun.opacity(isLocked ? 0.2 : 0.9), lineWidth: size * 0.04)
            }
            .grayscale(isLocked ? 1 : 0)
            .opacity(isLocked ? Theme.Fade.locked : 1)
    }
}
