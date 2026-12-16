import SwiftUI

/// One breast's timer: the "last side" tag, the clock with its pencil, and the Start/Stop pill.
struct SideTimer: View {
    let side: Side
    let seconds: Int
    let isRunning: Bool
    let isTagged: Bool
    let tint: Color
    let toggle: () -> Void
    let edit: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            LastSideTag(tint: tint)
                .padding(.horizontal, Theme.Spacing.xs)
                .opacity(isTagged ? 1 : 0)
                .accessibilityHidden(!isTagged)
            HStack(spacing: 0) {
                TimerReadout(seconds: seconds, isRunning: isRunning)
                    .accessibilityLabel("\(side.title) side, \(Format.duration(TimeInterval(seconds)))")
                EditTimeButton(label: "Edit \(side.title) time", isHidden: isRunning, action: edit)
                    .padding(.trailing, -Theme.Spacing.sm)
            }
            TimerPill(title: "\(isRunning ? "Stop" : "Start") \(side.title)", isRunning: isRunning, action: toggle)
        }
        .frame(maxWidth: .infinity)
        .animation(Motion.quick, value: isTagged)
    }
}
