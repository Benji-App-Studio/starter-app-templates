import SwiftUI

/// A full page that rides in on a row of clouds: from below for a flow, from above for a trophy.
struct CloudRise: Transition {
    var fromTop = false

    func body(content: Content, phase: TransitionPhase) -> some View {
        CloudRiseBody(content: content, isAway: !phase.isIdentity, fromTop: fromTop)
    }

    /// False, because the parts fade by themselves under Reduce Motion; `true` lets SwiftUI put a cut in.
    static let properties = TransitionProperties(hasMotion: false)
}

private struct CloudRiseBody<Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let content: Content
    let isAway: Bool
    let fromTop: Bool

    var body: some View {
        content
            .overlay(alignment: fromTop ? .bottom : .top) { crest }
            .visualEffect { [reduceMotion, isAway, fromTop, room = Theme.Size.crestRoom] effect, proxy in
                effect.offset(y: isAway && !reduceMotion ? (fromTop ? -1 : 1) * (proxy.size.height + room) : 0)
            }
            .opacity(isAway && reduceMotion ? 0 : 1)
    }

    /// Stands outside the page's edge, so it is only seen on the way.
    private var crest: some View {
        ZStack {
            CloudCrest(seed: 1).fill(Theme.Sky.bankBack).offset(y: -20)
            CloudCrest(seed: 4).fill(Theme.Sky.bankMiddle)
        }
        .frame(height: Theme.Size.crest)
        .rotationEffect(.degrees(fromTop ? 180 : 0))
        .offset(y: fromTop ? Theme.Size.crest * 1.4 : -Theme.Size.crest * 0.72)
        // Measured from the edge of the screen, not from the clock.
        .frame(maxHeight: .infinity, alignment: fromTop ? .bottom : .top)
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .opacity(reduceMotion ? 0 : 1)
    }
}
