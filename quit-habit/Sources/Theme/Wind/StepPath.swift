import SwiftUI

/// The pages a person has walked through in a flow. Back goes to the page before, so a skipped page is
/// never shown on the way back either.
@Observable
final class StepPath<Step: Hashable> {
    private(set) var steps: [Step]
    private(set) var isForward = true

    init(_ first: Step) {
        steps = [first]
    }

    var current: Step { steps[steps.count - 1] }

    func go(_ next: Step) {
        isForward = true
        steps.append(next)
    }

    func back() {
        guard steps.count > 1 else { return }
        isForward = false
        steps.removeLast()
    }

    /// Goes on to a page that has no way back (the end of a flow).
    func end(on last: Step) {
        isForward = true
        steps = [last]
    }
}

private struct StepTurn<Step: Hashable>: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let path: StepPath<Step>

    func body(content: Content) -> some View {
        content
            .environment(\.stepForward, path.isForward)
            .animation(Motion.reduced(Motion.turn, reduceMotion: reduceMotion), value: path.steps)
    }
}

extension View {
    /// Shows this page as the current one of `path` and turns pages with the wind.
    func stepPages<Step: Hashable>(_ path: StepPath<Step>) -> some View {
        ZStack {
            id(path.current).transition(GustTransition())
        }
        .modifier(StepTurn(path: path))
    }
}
