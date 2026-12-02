import SwiftUI

/// Today's plan as a row of small dials, one per planned session. A finished one shows the wedge of
/// its own length in the accent; one still to come is a dashed outline. Sessions past the goal add
/// dials of their own; past a full row the rest are counted ("+3").
struct TodaySlots: View {
    /// Finished sessions today, in the order they ended.
    let lengths: [Int]
    let goal: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var count: Int { max(goal, lengths.count) }
    private var shown: Int { count > Theme.Size.slotsMax ? Theme.Size.slotsMax - 1 : count }

    var body: some View {
        HStack(spacing: Theme.Size.slotGap) {
            ForEach(0..<shown, id: \.self) { index in
                if index < lengths.count {
                    MiniDial(minutes: lengths[index], tint: Theme.accent, size: Theme.Size.slot)
                } else {
                    EmptySlot()
                }
            }
            if count > shown {
                Text("+\(count - shown)")
                    .font(Theme.Typeface.caption.weight(.medium))
                    .foregroundStyle(Theme.secondary)
                    .monospacedDigit()
                    .fixedSize()
            }
        }
        .animation(reduceMotion ? nil : Motion.quick, value: lengths)
        .animation(reduceMotion ? nil : Motion.quick, value: goal)
        .accessibilityHidden(true)
    }
}
