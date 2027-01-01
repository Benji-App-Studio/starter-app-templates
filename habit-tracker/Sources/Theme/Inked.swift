import SwiftUI

extension EnvironmentValues {
    /// True for the moment before a page is replaced: its words go first, then the next page comes.
    @Entry var isLeaving = false
}

/// Words that come on behind a roller's edge when their page appears, one after the other, and go the
/// same way when it leaves. With Reduce Motion they are simply there.
private struct Inked: ViewModifier {
    let order: Int
    @Environment(\.isLeaving) private var isLeaving
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isShown = false

    func body(content: Content) -> some View {
        let visible = reduceMotion || (isShown && !isLeaving)
        content
            .modifier(InkEdge(shown: visible ? 1 : 0, leaving: isLeaving))
            .animation(isLeaving ? .easeIn(duration: 0.18) : Motion.words.delay(Double(order) * 0.07), value: visible)
            .onAppear { isShown = true }
    }
}

extension View {
    /// Comes on behind a roller's edge; `order` counts from the top of the page.
    func inked(_ order: Int = 0) -> some View {
        modifier(Inked(order: order))
    }
}
