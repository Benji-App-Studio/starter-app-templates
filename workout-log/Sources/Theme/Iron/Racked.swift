import SwiftUI

/// One part of a page. Parts slide on one after the other like plates onto a bar, and come off faster
/// than they went on.
struct Racked: ViewModifier {
    @Environment(\.pagePhase) private var phase
    @Environment(\.pageForward) private var isForward
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let order: Int

    func body(content: Content) -> some View {
        let side = isForward ? -phase : phase
        content
            .transaction { transaction in
                guard !reduceMotion, !transaction.disablesAnimations, transaction.animation != nil else { return }
                transaction.animation = phase == 0 ? Motion.arrive(order) : Motion.leave(order)
            } body: { view in
                view.visualEffect { [reduceMotion] effect, proxy in
                    // Far enough to be off the screen from anywhere on a page.
                    effect.offset(x: reduceMotion ? 0 : side * (max(proxy.size.width, 390) + 60))
                }
            }
            .modifier(StillFade(phase: phase))
    }
}

/// A part that stands still in a page turn: there with the new page, gone with the old one.
struct RackedStill: ViewModifier {
    @Environment(\.pagePhase) private var phase

    func body(content: Content) -> some View {
        content.transaction { $0.animation = nil } body: { $0.opacity(phase == 0 ? 1 : 0) }
    }
}

/// A full-screen panel that comes down over the page and goes up again.
struct Lowered: ViewModifier {
    @Environment(\.pagePhase) private var phase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .transaction { transaction in
                guard !reduceMotion, transaction.animation != nil else { return }
                transaction.animation = phase == 0 ? Motion.lower : Motion.raise
            } body: { view in
                view.visualEffect { [reduceMotion, phase] effect, proxy in
                    effect.offset(y: reduceMotion || phase == 0 ? 0 : -proxy.size.height - 200)
                }
            }
            .modifier(StillFade(phase: phase))
    }
}

extension View {
    /// Slides on and off when the page turns; `order` is its place among the parts.
    func racked(_ order: Int = 0) -> some View { modifier(Racked(order: order)) }
    /// Stands still when the page turns.
    func rackedStill() -> some View { modifier(RackedStill()) }
    /// Comes down over the page and goes up when it turns.
    func lowered() -> some View { modifier(Lowered()) }
}
