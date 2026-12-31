import SwiftUI

/// A glass filter pushed over a picture from the right. `progress` is the share of the picture it
/// covers: 0 shows `before`, 1 shows `after`, a half shows both. With Reduce Motion it fades.
struct FilterSlide<Before: View, After: View>: View {
    let progress: Double
    @ViewBuilder let before: Before
    @ViewBuilder let after: After

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var fades: Bool { reduceMotion && (progress == 0 || progress == 1) }

    var body: some View {
        ZStack {
            before
            after
                .mask { FilterArea(covered: fades ? 1 : progress) }
                .opacity(fades ? progress : 1)
            FilterEdge(covered: fades ? 0 : progress)
                .fill(Theme.Darkroom.paper)
                .accessibilityHidden(true)
        }
    }
}
