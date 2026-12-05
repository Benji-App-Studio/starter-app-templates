import SwiftUI

/// A big round timer: shows the time on that side and starts or stops it. Apricot while running.
struct TimerButton: View {
    let side: Side
    let seconds: Int
    let isRunning: Bool
    var isLastSide = false
    var showsEdit = true
    let toggle: () -> Void
    var edit: () -> Void = {}

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Text("last side")
                .font(Theme.Typeface.micro.weight(.semibold))
                .foregroundStyle(Theme.accent)
                .padding(.horizontal, Theme.Spacing.xs)
                .padding(.vertical, 2)
                .background(Theme.accent.opacity(0.12), in: .capsule)
                .opacity(isLastSide ? 1 : 0)
                .accessibilityHidden(!isLastSide)
            Button(action: toggle) {
                VStack(spacing: Theme.Spacing.xxs) {
                    Text(Format.clock(seconds))
                        .font(.system(.title, design: .serif, weight: .medium).monospacedDigit())
                        .contentTransition(.numericText())
                    Text(isRunning ? "Stop \(side == .single ? "" : side.title)" : "Start \(side == .single ? "" : side.title)")
                        .font(Theme.Typeface.callout.weight(.semibold))
                }
                .foregroundStyle(isRunning ? Theme.onApricot : Theme.ink)
                .frame(width: 136, height: 136)
                .background(isRunning ? Theme.apricot : Theme.surface, in: .circle)
                .overlay { Circle().strokeBorder(isRunning ? .clear : Theme.hairline, lineWidth: 1) }
                .shadow(color: (isRunning ? Theme.apricot : Theme.ink).opacity(isRunning ? 0.3 : 0.06), radius: 12, y: 4)
                .contentShape(.circle)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(isRunning ? "Stop \(side.title) timer" : "Start \(side.title) timer")
            .accessibilityValue(Format.duration(TimeInterval(seconds)))
            if showsEdit {
                Button(action: edit) {
                    Label("Edit", systemImage: "pencil")
                        .labelStyle(.iconOnly)
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(Theme.secondary)
                        .frame(width: Theme.Size.minTap, height: Theme.Size.minTap)
                        .contentShape(.rect)
                }
                .accessibilityLabel("Edit \(side.title) time")
                .disabled(isRunning)
                .opacity(isRunning ? 0.3 : 1)
            }
        }
        .animation(Motion.quick, value: isRunning)
        .animation(Motion.quick, value: isLastSide)
    }
}
