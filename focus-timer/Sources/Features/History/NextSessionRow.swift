import SwiftUI

/// The last row of Today in History: the next open session as a dashed slot. It is the action: a
/// tap opens the Focus tab with the dial ready. With nothing saved yet it is the first thing History
/// asks for; once the goal is met it offers one more.
struct NextSessionRow: View {
    /// Sessions finished today.
    let done: Int
    let goal: Int
    let focusMinutes: Int
    let onSetDial: () -> Void

    private var title: String {
        if done == 0 { return "Your first session" }
        if done < goal { return "Session \(done + 1) of \(goal)" }
        return "One more session"
    }

    var body: some View {
        Button(action: onSetDial) {
            AdaptiveStack {
                EmptySlot(size: Theme.Size.rowGlyph, showsPlus: true)
                Text(title)
                    .font(Theme.Typeface.body.weight(.medium))
                    .foregroundStyle(Theme.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("\(focusMinutes) min")
                    .font(Theme.Typeface.subheadline)
                    .foregroundStyle(Theme.secondary)
                    .monospacedDigit()
                    .fixedSize()
            }
            .padding(.horizontal, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.row)
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .strokeBorder(
                        Theme.secondary.opacity(Theme.Opacity.slot),
                        style: StrokeStyle(lineWidth: Theme.Stroke.hairline, dash: Theme.Size.goalDash)
                    )
            }
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .padding(.vertical, Theme.Spacing.xs)
        .listRowInsets(EdgeInsets(top: 0, leading: Theme.Spacing.gutter, bottom: 0, trailing: Theme.Spacing.gutter))
        .listRowSeparator(.hidden)
        .listRowBackground(Color.clear)
        .accessibilityLabel("Set the dial for \(title.lowercased()), \(TimeFormat.spokenMinutes(focusMinutes))")
        .accessibilityHint("Opens the Focus tab.")
    }
}
