import SwiftUI

/// The open slot at the end of the list: a dashed moon with a plus, "Log a past fast" and one line
/// that fits the moment. With nothing saved yet it is the whole list, so the empty slot is the action.
struct AddFastRow: View {
    let detail: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                ZStack {
                    Circle()
                        .strokeBorder(Theme.muted, style: StrokeStyle(lineWidth: Theme.Moon.slotStroke, dash: Theme.Moon.slotDash))
                    Image(systemName: "plus")
                        .font(Theme.Typeface.caption.weight(.semibold))
                        .foregroundStyle(Theme.accent)
                }
                .padding(Theme.Moon.todayRing + Theme.Moon.todayGap)
                .frame(width: Theme.Size.rowMoon, height: Theme.Size.rowMoon)
                .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text("Log a past fast")
                        .font(Theme.Typeface.ratio)
                        .foregroundStyle(Theme.accent)
                    Text(detail)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(minHeight: Theme.Size.listRow)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
