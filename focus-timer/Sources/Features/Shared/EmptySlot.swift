import SwiftUI

/// A session that has not happened yet: the outline of a small dial, dashed. Today's open slots on
/// the Focus screen and the row that invites the next session in History use it.
struct EmptySlot: View {
    var size = Theme.Size.slot
    /// A plus inside, when the slot itself is the action.
    var showsPlus = false

    var body: some View {
        ZStack {
            Circle()
                .strokeBorder(
                    Theme.secondary.opacity(Theme.Opacity.slot),
                    style: StrokeStyle(lineWidth: Theme.Stroke.hairline, dash: Theme.Size.goalDash)
                )
            if showsPlus {
                Image(systemName: "plus")
                    .font(Theme.Typeface.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.accent)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
