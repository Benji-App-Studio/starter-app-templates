import SwiftUI

/// Kip in one pose. He moves with the page he stands on, never by himself. On a low page he is smaller.
struct Mascot: View {
    let pose: MascotPose
    var size: CGFloat = Theme.Size.mascotLarge

    @Environment(\.pageHeight) private var pageHeight

    var body: some View {
        let side = min(size, pageHeight * Theme.Size.mascotShare)
        Image(decorative: pose.rawValue)
            .resizable()
            .scaledToFit()
            .frame(width: side, height: side)
    }
}
