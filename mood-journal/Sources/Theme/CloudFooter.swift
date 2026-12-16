import SwiftUI

/// Soft card-coloured clouds along the bottom of a page, drawn from overlapping circles so they
/// follow light and dark. Purely decorative.
struct CloudFooter: View {
    /// Each puff: horizontal centre as a fraction of the width, diameter as a fraction of the width,
    /// and how far the puff's top sits below the footer's top.
    private let puffs: [(x: CGFloat, size: CGFloat, drop: CGFloat)] = [
        (0.02, 0.42, 40), (0.30, 0.36, 22), (0.55, 0.44, 48), (0.80, 0.34, 18), (1.02, 0.46, 36),
    ]

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            ZStack(alignment: .topLeading) {
                ForEach(puffs.indices, id: \.self) { index in
                    let puff = puffs[index]
                    Circle()
                        .fill(Theme.card)
                        .frame(width: width * puff.size, height: width * puff.size)
                        .position(x: width * puff.x, y: puff.drop + width * puff.size / 2)
                }
            }
            .shadow(color: Theme.plum.opacity(0.06), radius: 12, y: -4)
        }
        .frame(height: Theme.Size.cloudFooter)
        .ignoresSafeArea(edges: .bottom)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
