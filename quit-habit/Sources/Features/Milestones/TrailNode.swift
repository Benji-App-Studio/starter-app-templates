import SwiftUI

/// A marker: filled green once reached, larger and gold when it is next, hollow while locked.
struct TrailNode: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let state: TrailNodeState

    var body: some View {
        let size = state == .next ? Theme.Size.trailNextNode : Theme.Size.trailNode
        Circle()
            .fill(fillColor)
            .strokeBorder(strokeColor, lineWidth: Theme.Stroke.node)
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
