import SwiftUI

/// One part of a page in the wind. The first part goes first; the others follow a moment later.
struct Gust: ViewModifier {
    private let wind = WindPhase()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let order: Int

    func body(content: Content) -> some View {
        let phase = wind.value
        let away = wind.side
        content
            .transaction { transaction in
                guard !reduceMotion, !transaction.disablesAnimations, transaction.animation != nil else { return }
                transaction.animation = phase == 0 ? Motion.arrive(order) : Motion.leave(order)
            } body: { view in
                view
                    .visualEffect { [reduceMotion] effect, proxy in
                        // Far enough to be out of the screen from anywhere in a page. A part leans into
                        // the wind and rises a little on its way.
                        effect
                            .rotationEffect(.degrees(reduceMotion ? 0 : away * 5), anchor: .bottom)
                            .offset(x: reduceMotion ? 0 : away * (max(proxy.size.width, 390) + 60), y: reduceMotion ? 0 : -abs(away) * 26)
                    }
            }
            .modifier(StillFade(phase: phase))
    }
}

/// The page turn under Reduce Motion. SwiftUI skips the way in of a new page then, so the fade starts
/// by itself when the part appears.
private struct StillFade: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let phase: Double
    @State private var hasAppeared = false

    func body(content: Content) -> some View {
        let isVisible = !reduceMotion || (phase == 0 && hasAppeared)
        content
            .opacity(isVisible ? 1 : 0)
            .animation(reduceMotion ? Motion.stillTurn(isArriving: isVisible) : nil, value: isVisible)
            .onAppear { hasAppeared = true }
    }
}

/// A part that stands still in a page turn: it is there with the new page and gone with the old one.
struct GustStill: ViewModifier {
    private let wind = WindPhase()

    func body(content: Content) -> some View {
        let phase = wind.value
        content
            .transaction { $0.animation = nil } body: { $0.opacity(phase == 0 ? 1 : 0) }
    }
}

/// A dock at the bottom edge (a wheel): it comes up with the page and goes down with it.
struct GustDock: ViewModifier {
    private let wind = WindPhase()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        let phase = wind.value
        content
            .transaction { transaction in
                guard !reduceMotion, !transaction.disablesAnimations, transaction.animation != nil else { return }
                transaction.animation = phase == 0 ? Motion.arrive(1) : Motion.leave(0)
            } body: { view in
                view
                    .visualEffect { [reduceMotion, phase] effect, proxy in
                        effect.offset(y: reduceMotion ? 0 : abs(phase) * (proxy.size.height + 60))
                    }
            }
            .modifier(StillFade(phase: phase))
    }
}

extension View {
    /// Carried by the wind when the page turns; `order` is its place in the row of parts.
    func gust(_ order: Int = 0) -> some View { modifier(Gust(order: order)) }
    /// Stands still when the page turns.
    func gustStill() -> some View { modifier(GustStill()) }
    /// Goes down and comes up at the bottom edge when the page turns.
    func gustDock() -> some View { modifier(GustDock()) }
}
