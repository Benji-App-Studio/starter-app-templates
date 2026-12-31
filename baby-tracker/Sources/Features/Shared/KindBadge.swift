import SwiftUI

/// The drawing of an entry kind on a soft square in its family's tint.
struct KindBadge: View {
    let icon: String
    let tint: Color

    init(kind: LogKind) {
        icon = kind.icon
        tint = kind.tint
    }

    init(icon: String, tint: Color) {
        self.icon = icon
        self.tint = tint
    }

    var body: some View {
        ArtIcon(name: icon, size: 30)
            .frame(width: Theme.Size.badge, height: Theme.Size.badge)
            .background(tint.opacity(Theme.badgeStrength), in: .rect(cornerRadius: Theme.Radius.control))
            .accessibilityHidden(true)
    }
}
