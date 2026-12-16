import SwiftUI

/// The soft disc behind a Settings symbol. It scales with the text, so it never crowds the title at
/// larger sizes.
struct BadgeIcon<Icon: View>: View {
    let tint: Color
    @ViewBuilder var icon: Icon

    @ScaledMetric(relativeTo: .body) private var disc: CGFloat = 32

    var body: some View {
        icon
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(tint)
            .frame(width: disc, height: disc)
            .background(tint.opacity(0.14), in: .circle)
            .accessibilityHidden(true)
    }
}
