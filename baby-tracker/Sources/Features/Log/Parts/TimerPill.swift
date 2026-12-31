import SwiftUI

/// "Start timer" / "Stop timer" under a timer: an outlined capsule at rest, filled apricot while running.
struct TimerPill: View {
    let title: String
    let isRunning: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.body.weight(.medium))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .foregroundStyle(isRunning ? Theme.onApricot : Theme.ink)
                .padding(.horizontal, Theme.Spacing.lg)
                .frame(minWidth: 112, minHeight: Theme.Size.minTap)
                .background(isRunning ? Theme.apricot : Theme.surface, in: .capsule)
                .overlay { Capsule().strokeBorder(isRunning ? .clear : Theme.ink.opacity(0.75), lineWidth: 1) }
                .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isRunning)
    }
}
