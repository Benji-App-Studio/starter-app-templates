import SwiftUI

/// The one cover of the app: the light of the sky with the open pages in it. A page opened from another
/// one blows it aside; closing brings it back as it was left. `path` and `isForward` come in by value, so
/// the last page stays on screen while the whole cover leaves.
struct FlowHost: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let path: [MainSheet]
    let isForward: Bool

    var body: some View {
        ZStack {
            // Only the light of the sky: pages with much text stand on it.
            LinearGradient(colors: [Theme.Sky.top, Theme.background], startPoint: .top, endPoint: UnitPoint(x: 0.5, y: 0.5))
                .ignoresSafeArea()
            ForEach(Array(path.enumerated()), id: \.element.id) { index, sheet in
                let isTop = index == path.count - 1
                MainSheetView(sheet: sheet)
                    .environment(\.heldPhase, isTop ? 0 : 1)
                    .environment(\.flowLeading, index > 0 ? .back : .close)
                    .environment(\.isInFront, isTop)
                    .allowsHitTesting(isTop)
                    .accessibilityHidden(!isTop)
                    .zIndex(Double(index))
                    .transition(GustTransition(isFlow: true))
            }
        }
        .environment(\.flowForward, isForward)
        .animation(Motion.reduced(Motion.turn, reduceMotion: reduceMotion), value: path)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
    }
}
