import SwiftUI

/// Noa is typing. Three dots pulse in turn; under Reduce Motion they hold still.
struct TypingDots: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(alignment: .bottom, spacing: Theme.Spacing.xs) {
            CoachAvatar()
            TimelineView(.animation(minimumInterval: 1 / 30, paused: reduceMotion)) { timeline in
                let time = timeline.date.timeIntervalSinceReferenceDate
                HStack(spacing: 5) {
                    ForEach(0..<3, id: \.self) { index in
                        Circle()
                            .fill(Theme.secondary)
                            .frame(width: 7, height: 7)
                            .opacity(reduceMotion ? 0.6 : 0.35 + 0.65 * pulse(time, index))
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.md)
            .background(Theme.bubble, in: .rect(cornerRadius: Theme.Radius.bubble))
            Spacer()
        }
        .accessibilityElement()
        .accessibilityLabel("Noa is typing")
    }

    private func pulse(_ time: TimeInterval, _ index: Int) -> Double {
        let phase = (time * 2.2 - Double(index) * 0.35).truncatingRemainder(dividingBy: 2.2)
        return max(0, sin(min(max(phase, 0), .pi)))
    }
}
