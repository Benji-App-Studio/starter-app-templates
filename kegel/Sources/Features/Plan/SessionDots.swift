import SwiftUI

/// The three numbered Kegel sessions on the plan row. Each is its own button.
struct SessionDots: View {
    let done: Set<Int>
    let isLocked: (Int) -> Bool
    let onStart: (Int) -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(1...Program.sessionsPerDay, id: \.self) { slot in
                let isDone = done.contains(slot)
                let locked = isLocked(slot)
                Button { onStart(slot) } label: {
                    VStack(spacing: Theme.Spacing.xxs) {
                        ZStack {
                            Circle()
                                .fill(isDone ? Theme.accent : Theme.well)
                            if locked && !isDone {
                                Image(systemName: "lock.fill")
                                    .font(Theme.Typeface.small)
                                    .foregroundStyle(Theme.faint)
                            } else {
                                Text("\(slot)")
                                    .font(Theme.Typeface.callout.weight(.bold).monospacedDigit())
                                    .foregroundStyle(isDone ? Theme.onAccent : Theme.ink)
                            }
                        }
                        .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                        Text("Optional")
                            .font(Theme.Typeface.small)
                            .foregroundStyle(Theme.faint)
                            .opacity(slot == Program.sessionsPerDay ? 1 : 0)
                            .accessibilityHidden(true)
                    }
                }
                .buttonStyle(PressStyle())
                .motion(Motion.quick, value: isDone)
                .accessibilityLabel("Session \(slot)\(slot == Program.sessionsPerDay ? ", optional" : "")\(isDone ? ", done" : "")\(locked && !isDone ? ", premium" : "")")
            }
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
