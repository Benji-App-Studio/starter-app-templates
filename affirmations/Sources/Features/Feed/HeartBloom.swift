import SwiftUI

/// The big heart that opens over a card when it is favorited, then fades. Each change of
/// `trigger` plays it once. With Reduce Motion it only fades.
struct HeartBloom: View {
    let trigger: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private enum Phase: CaseIterable {
        case rest, open, gone

        var scale: CGFloat {
            switch self {
            case .rest: 0.6
            case .open: 1
            case .gone: 1.08
            }
        }

        var opacity: Double { self == .open ? 0.95 : 0 }
    }

    var body: some View {
        Image(systemName: "heart.fill")
            .font(.system(size: 120))
            .foregroundStyle(.white)
            .shadow(color: .black.opacity(0.25), radius: 12, y: 4)
            .phaseAnimator(Phase.allCases, trigger: trigger) { heart, phase in
                heart
                    .scaleEffect(reduceMotion ? 1 : phase.scale)
                    .opacity(phase.opacity)
            } animation: { phase in
                phase == .gone ? Motion.bloom.delay(0.25) : Motion.bloom
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
