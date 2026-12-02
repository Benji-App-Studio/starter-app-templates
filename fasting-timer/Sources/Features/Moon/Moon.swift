import SwiftUI

/// One night as a moon: a dark disc lit by the share of its goal, full and gold once the goal is
/// reached, dawn blue while the fast runs. Today carries a thin dawn ring. The caller gives the
/// moon its frame and its VoiceOver reading.
struct Moon: View {
    let kind: MoonKind
    var isToday = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var litColor: Color {
        switch kind {
        case .reached: Theme.gold
        case .running: Theme.accent
        case .partial, .none: Theme.muted
        }
    }

    var body: some View {
        ZStack {
            Circle()
                .fill(Theme.track)
            // The dark part keeps an edge, so an empty night still reads on the sky.
            if kind != .reached {
                Circle()
                    .strokeBorder(Theme.muted, lineWidth: Theme.Stroke.hairline)
            }
            MoonPhase(lit: kind.lit)
                .fill(litColor)
        }
        .padding(Theme.Moon.todayRing + Theme.Moon.todayGap)
        .overlay {
            if isToday {
                Circle()
                    .strokeBorder(Theme.accent, lineWidth: Theme.Moon.todayRing)
            }
        }
        .animation(reduceMotion ? nil : Motion.ring, value: kind.lit)
        .animation(Motion.ring, value: kind == .reached)
        .accessibilityHidden(true)
    }
}
