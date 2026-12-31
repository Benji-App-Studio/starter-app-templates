import SwiftUI

/// Pages of time beside each other: the next day comes from the right, the day before from the left.
struct TimeSlide: Transition {
    let forward: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content, phase: TransitionPhase) -> some View {
        let side: Double = switch phase {
        case .willAppear: forward ? 1 : -1
        case .identity: 0
        case .didDisappear: forward ? -1 : 1
        }
        content
            .visualEffect { [reduceMotion] effect, proxy in
                effect.offset(x: reduceMotion ? 0 : side * (proxy.size.width + Theme.Spacing.gutter * 2))
            }
            .opacity(reduceMotion && !phase.isIdentity ? 0 : 1)
    }
}
