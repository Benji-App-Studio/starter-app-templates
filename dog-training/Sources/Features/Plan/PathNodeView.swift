import SwiftUI

/// One stop on the trail. Done: a mint stone with a paw print. Next: a warm stone for Biscuit to stand on, with
/// what to do under its title. Later: a small quiet picture of what comes.
struct PathNodeView: View {
    let node: PlanNode
    let state: PathNodeState
    /// The step opens with a subscription this person does not have.
    let isPaid: Bool
    let remaining: Int
    let action: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xxs) {
                ZStack {
                    switch state {
                    case .done:
                        stone(fill: Theme.mint, edge: Theme.mintEdge, size: 62)
                            .overlay {
                                Image(systemName: "pawprint.fill")
                                    .font(.title2)
                                    .foregroundStyle(Theme.onMint)
                                    .rotationEffect(.degrees(-10))
                                    .offset(y: -2)
                            }
                            .transition(reduceMotion ? AnyTransition.opacity : AnyTransition(Stamped()))
                    case .current:
                        stone(fill: Theme.accent, edge: Theme.accentEdge, size: 84)
                            .overlay(alignment: .topTrailing) {
                                if isPaid { badge }
                            }
                    case .locked, .pro:
                        stone(fill: Theme.surface, edge: Theme.sandEdge, size: 70)
                            .overlay {
                                Mascot(pose: node.pose, size: 58)
                                    .saturation(0.25)
                                    .opacity(0.62)
                                    .offset(y: -2)
                            }
                            .overlay(alignment: .topTrailing) {
                                badge.offset(x: 5, y: -3)
                            }
                    }
                }
                .frame(width: Theme.Size.pathNode, height: Theme.Size.pathNode)
                .animation(Motion.stamp, value: state)
                Text(node.title)
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(state == .locked || state == .pro ? Theme.muted : Theme.ink)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .padding(.horizontal, Theme.Spacing.xs)
                    .padding(.vertical, 2)
                    .background(Theme.background.opacity(0.86), in: .rect(cornerRadius: Theme.Radius.small))
                if state == .current {
                    Text(call)
                        .font(Theme.Typeface.caption.weight(.semibold))
                        .foregroundStyle(Theme.onAccent)
                        .padding(.horizontal, Theme.Spacing.sm)
                        .padding(.vertical, Theme.Spacing.xxs)
                        .background(Theme.accent, in: .capsule)
                        .transition(WordSwap())
                }
            }
            .frame(width: Theme.Size.pathNode * 1.75)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .accessibilityLabel(node.title)
        .accessibilityValue(accessibilityState)
    }

    /// A round stone seen a little from above.
    private func stone(fill: Color, edge: Color, size: CGFloat) -> some View {
        ZStack {
            Circle().fill(edge).offset(y: 5)
            Circle().fill(fill)
        }
        .frame(width: size, height: size)
    }

    private var badge: some View {
        Image(systemName: isPaid ? "crown.fill" : "lock.fill")
            .font(.system(size: 11, weight: .bold))
            .foregroundStyle(isPaid ? Theme.onCaramel : Theme.muted)
            .frame(width: Theme.Size.icon, height: Theme.Size.icon)
            .background(isPaid ? Theme.caramel : Theme.well, in: .circle)
            .overlay { Circle().strokeBorder(Theme.surface, lineWidth: Theme.Stroke.selected) }
    }

    private var call: String {
        guard case .course(let course) = node else { return "Start" }
        if remaining == course.lessons.count { return remaining == 1 ? "1 lesson" : "\(remaining) lessons" }
        return "\(remaining) more to go"
    }

    private var accessibilityState: String {
        switch state {
        case .done: "Done"
        case .current: isPaid ? "Up next, included with a subscription" : remaining > 1 ? "Up next, \(remaining) lessons" : "Up next"
        case .locked: "Locked until the step before is done"
        case .pro: "Included with a subscription"
        }
    }
}
