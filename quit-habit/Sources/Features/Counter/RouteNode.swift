import SwiftUI

/// A marker on the counter's route: the small form of the trail node. Filled green once reached,
/// larger and gold when it is next, hollow while ahead.
struct RouteNode: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let state: TrailNodeState

    var body: some View {
        let size = state == .next ? Theme.Size.routeNextNode : Theme.Size.routeNode
        Circle()
            .fill(fillColor)
            .strokeBorder(strokeColor, lineWidth: Theme.Stroke.progress)
            .frame(width: size, height: size)
            .animation(reduceMotion ? nil : Motion.step, value: state)
    }

    private var fillColor: Color {
        switch state {
        case .reached: Theme.accent
        case .next: Theme.goldWash
        case .locked: Theme.surface
        }
    }

    private var strokeColor: Color {
        switch state {
        case .reached: Theme.accent
        case .next: Theme.gold
        case .locked: Theme.sunken
        }
    }
}
