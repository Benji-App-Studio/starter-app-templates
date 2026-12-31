import SwiftUI

/// One breast's timer: a tap starts it or hands over from the other side. The filled field belongs to
/// the running side and slides across with the feed.
struct SideTimer: View {
    let side: Side
    let seconds: Int
    let isRunning: Bool
    /// The side the last feed ended on, or this one did.
    let isLast: Bool
    let field: Namespace.ID
    let toggle: () -> Void
    let edit: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Button(action: toggle) {
                VStack(spacing: Theme.Spacing.xs) {
                    Text(side.title)
                        .font(Theme.Typeface.rowLabel)
                    TimerReadout(seconds: seconds, isRunning: isRunning)
                    Label(isRunning ? "Pause" : seconds > 0 ? "Go on" : "Start", systemImage: isRunning ? "pause.fill" : "play.fill")
                        .font(Theme.Typeface.caption.weight(.semibold))
                        .contentTransition(.symbolEffect(.replace))
                }
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.sideTimer)
                .background {
                    ZStack {
                        shape.fill(Theme.raised.opacity(0.5))
                        if isRunning {
                            shape.fill(Theme.Tint.feed)
                                .matchedGeometryEffect(id: "field", in: field)
                                .transition(.identity)
                        }
                        shape.strokeBorder(Theme.outline, lineWidth: 1)
                    }
                }
                .contentShape(shape)
            }
            .buttonStyle(PressStyle())
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(side.title) side, \(Format.duration(TimeInterval(seconds)))\(isLast ? ", last side" : "")")
            .accessibilityHint(isRunning ? "Pauses the timer" : "Starts the timer on this side")
            .accessibilityAddTraits(isRunning ? [.isButton, .isSelected] : .isButton)
            Button(action: edit) {
                Text(isLast ? "Last side · Edit" : "Edit time")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.minTap)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .disabled(isRunning)
            .opacity(isRunning ? 0 : 1)
            .accessibilityLabel("Edit \(side.title.lowercased()) time")
        }
    }

    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: Theme.Radius.card) }
}
