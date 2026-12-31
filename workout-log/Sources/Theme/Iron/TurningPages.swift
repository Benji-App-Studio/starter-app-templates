import SwiftUI

/// Shows the page for `step` and turns pages when it changes. `isForward` says which way the turn goes.
struct TurningPages<Step: Hashable, Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let step: Step
    let isForward: Bool
    @ViewBuilder let content: (Step) -> Content

    var body: some View {
        ZStack {
            content(step)
                .id(step)
                .transition(PageTurn())
        }
        .environment(\.pageForward, isForward)
        .animation(Motion.reduced(Motion.turn, reduceMotion: reduceMotion), value: step)
    }
}

/// Shows the pane for the selected tab. Panes slide past each other in the order of their tabs.
struct SlidingPanes<Tab: Hashable, Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let tabs: [Tab]
    let selection: Tab
    @ViewBuilder let content: (Tab) -> Content
    /// The pane on screen follows the selection a moment later, when the way to slide is known.
    @State private var shown: Tab?
    @State private var isForward = true

    var body: some View {
        let tab = shown ?? selection
        ZStack(alignment: .top) {
            content(tab)
                .id(tab)
                .transition(PaneTurn())
        }
        .environment(\.paneForward, isForward)
        .onChange(of: selection) { old, new in
            shown = old
            isForward = (tabs.firstIndex(of: new) ?? 0) >= (tabs.firstIndex(of: old) ?? 0)
            withAnimation(Motion.reduced(Motion.pane, reduceMotion: reduceMotion)) { shown = new }
        }
    }
}
