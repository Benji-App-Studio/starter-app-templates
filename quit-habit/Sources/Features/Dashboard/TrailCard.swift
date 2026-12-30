import SwiftUI

/// The way to the next goal: a dotted trail over the hills with the person's avatar on it and the
/// goal's flag at the end.
struct TrailCard: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let goal: Goal
    let progress: Double
    @State private var walked = 0.0

    var body: some View {
        NavigationLink(value: goal.category == .trophies ? DashboardRoute.trophies : .category(goal.category)) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                        Text("Next goal")
                            .font(Theme.Typeface.small)
                            .foregroundStyle(Theme.secondary)
                        Spacer(minLength: 0)
                        Text(progress, format: .percent.precision(.fractionLength(0)).rounded(rule: .down))
                            .font(Theme.Typeface.labelStrong)
                            .foregroundStyle(Theme.accentInk)
                            .monospacedDigit()
                    }
                    Text(goal.title(currencyCode: model.profile.currencyCode))
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.leading)
                }
                GeometryReader { proxy in trail(in: proxy.size) }
                    .frame(height: Theme.Size.trail)
                    .accessibilityHidden(true)
            }
            .card()
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .onChange(of: progress, initial: true) {
            withAnimation(Motion.reduced(Motion.walk, reduceMotion: reduceMotion)) { walked = progress }
        }
    }

    private func trail(in size: CGSize) -> some View {
        let line = TrailLine()
        // The walker keeps clear of the flag until the goal is reached.
        let place = walked * 0.80
        return ZStack {
            line.stroke(Theme.rail, style: StrokeStyle(lineWidth: 4, lineCap: .round, dash: [0.5, 10]))
            line.trim(from: 0, to: place)
                .stroke(goal.category.tint, style: StrokeStyle(lineWidth: 5, lineCap: .round))
            IconWell(symbol: goal.category.symbol, tint: goal.category.tint, size: Theme.Size.trailWalker)
                .background(Theme.surface, in: .circle)
                .position(TrailLine.point(at: 1, in: size))
            AvatarView(style: model.avatar, size: Theme.Size.trailWalker)
                .overlay { Circle().strokeBorder(Theme.surface, lineWidth: 2.5) }
                .modifier(OnTrail(place: place, size: size))
        }
    }
}
