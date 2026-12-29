import SwiftUI

/// Fresh treats flying from the middle of the screen into their pills, one after another. The
/// caller adds them to the pill when they land.
struct TreatFlight: View {
    let reward: Reward
    let targets: [Currency: CGPoint]
    let onLanded: () -> Void
    @State private var start = Date.now

    private static let most = 9

    var body: some View {
        GeometryReader { proxy in
            let from = CGPoint(x: proxy.size.width / 2, y: proxy.size.height * 0.5)
            TimelineView(.animation) { context in
                let elapsed = context.date.timeIntervalSince(start)
                ZStack {
                    ForEach(treats, id: \.index) { treat in
                        let share = min(max((elapsed - Double(treat.index) * Motion.flightGap) / Motion.flight, 0), 1)
                        Image(decorative: treat.currency.icon)
                            .resizable()
                            .scaledToFit()
                            .frame(width: Theme.Size.flyingTreat)
                            .scaleEffect(1 - share * 0.25)
                            .opacity(share <= 0 || share >= 1 ? 0 : 1)
                            .position(point(treat, share: share, from: from))
                    }
                }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .task {
            let last = Double(treats.count - 1) * Motion.flightGap + Motion.flight
            try? await Task.sleep(for: .seconds(last))
            onLanded()
        }
    }

    private var treats: [(index: Int, currency: Currency)] {
        let cookies = Array(repeating: Currency.cookies, count: min(reward.cookies, Self.most))
        let pies = Array(repeating: Currency.pies, count: min(reward.pies, Self.most / 2))
        return (cookies + pies).enumerated().map { ($0.offset, $0.element) }
    }

    /// An arc that fans out sideways first, then closes in on the pill.
    private func point(_ treat: (index: Int, currency: Currency), share: Double, from: CGPoint) -> CGPoint {
        let to = targets[treat.currency] ?? .zero
        let ease = share * share * (3 - 2 * share)
        let side: CGFloat = treat.index.isMultiple(of: 2) ? 1 : -1
        let bend = CGPoint(x: from.x + side * CGFloat(50 + treat.index * 14), y: from.y - 40)
        let rest = 1 - ease
        return CGPoint(
            x: rest * rest * from.x + 2 * rest * ease * bend.x + ease * ease * to.x,
            y: rest * rest * from.y + 2 * rest * ease * bend.y + ease * ease * to.y
        )
    }
}
