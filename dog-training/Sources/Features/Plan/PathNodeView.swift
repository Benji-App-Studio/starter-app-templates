import SwiftUI

/// One stop on the path: Biscuit in a round tile with a ring, a tick, a lock or a count badge, and
/// the title under it. The current stop breathes slowly unless Reduce Motion is on.
struct PathNodeView: View {
    let node: PlanNode
    let state: PathNodeState
    let remaining: Int
    let action: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var glow = false

    private var ring: Color {
        switch state {
        case .done: Theme.mint
        case .current: Theme.accent
        case .locked, .pro: Theme.track
        }
    }

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xs) {
                ZStack {
                    Circle()
                        .fill(state == .current ? Theme.accentSoft : Theme.surface)
                    Mascot(pose: node.pose, size: Theme.Size.pathNode * 0.78)
                        .saturation(state == .locked || state == .pro ? 0.2 : 1)
                        .opacity(state == .locked || state == .pro ? 0.6 : 1)
                    Circle()
                        .strokeBorder(ring, lineWidth: Theme.Stroke.path)
                    Circle()
                        .stroke(Theme.accent.opacity(0.35), lineWidth: Theme.Stroke.path)
                        .scaleEffect(glow ? 1.16 : 1)
                        .opacity(state == .current && glow ? 0 : (state == .current ? 1 : 0))
                }
                .frame(width: Theme.Size.pathNode, height: Theme.Size.pathNode)
                .overlay(alignment: .topTrailing) { badge }
                Text(node.title)
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(state == .locked || state == .pro ? Theme.muted : Theme.ink)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .frame(width: Theme.Size.pathNode * 1.6)
            }
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .accessibilityLabel(node.title)
        .accessibilityValue(accessibilityState)
        .onAppear(perform: startGlow)
        .onChange(of: state) { startGlow() }
    }

    @ViewBuilder private var badge: some View {
        switch state {
        case .done:
            badgeCircle(symbol: "checkmark", fill: Theme.mint, ink: Theme.onMint)
        case .locked:
            badgeCircle(symbol: "lock.fill", fill: Theme.well, ink: Theme.muted)
        case .pro:
            badgeCircle(symbol: "crown.fill", fill: Theme.caramel, ink: Theme.onCaramel)
        case .current:
            if remaining > 0 {
                Text("\(remaining)")
                    .font(Theme.Typeface.badge.monospacedDigit())
                    .foregroundStyle(Theme.onAccent)
                    .frame(minWidth: Theme.Size.icon, minHeight: Theme.Size.icon)
                    .background(Theme.accent, in: .circle)
            }
        }
    }

    private func badgeCircle(symbol: String, fill: Color, ink: Color) -> some View {
        Image(systemName: symbol)
            .font(.caption.weight(.bold))
            .foregroundStyle(ink)
            .frame(width: Theme.Size.icon + 4, height: Theme.Size.icon + 4)
            .background(fill, in: .circle)
            .overlay { Circle().strokeBorder(Theme.surface, lineWidth: Theme.Stroke.selected) }
            .accessibilityHidden(true)
    }

    private var accessibilityState: String {
        switch state {
        case .done: "Done"
        case .current: remaining > 1 ? "Up next, \(remaining) lessons" : "Up next"
        case .locked: "Locked until the step before is done"
        case .pro: "Included with a subscription"
        }
    }

    private func startGlow() {
        guard state == .current, !reduceMotion else {
            glow = false
            return
        }
        glow = false
        withAnimation(.smooth(duration: 1.6).repeatForever(autoreverses: false)) { glow = true }
    }
}
