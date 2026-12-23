import SwiftUI

/// One milestone, full width: the text in serif, "Age 9m 3d" once reached, and a check / plus circle.
/// Tap the circle to toggle; tap a reached milestone's text to edit the date.
struct MilestoneRow: View {
    let item: Milestone
    let entry: LogEntry?
    let birthDate: Date?
    let toggle: () -> Void
    let open: (LogEntry) -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button {
                if let entry { open(entry) } else { toggle() }
            } label: {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(item.text)
                        .font(Theme.Typeface.rowLabel)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.leading)
                    if let entry, let birthDate {
                        Text(Format.ageShort(birth: birthDate, at: entry.start))
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                            .transition(.opacity)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, Theme.Spacing.sm)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityHidden(true)
            Button(action: toggle) {
                ZStack {
                    Circle().fill(Theme.accent).opacity(entry == nil ? 0 : 1)
                    Circle().strokeBorder(Theme.ink, lineWidth: 1.5).opacity(entry == nil ? 1 : 0)
                    Image(systemName: entry == nil ? "plus" : "checkmark")
                        .font(.body.weight(.medium))
                        .foregroundStyle(entry == nil ? Theme.ink : Theme.onAccent)
                        .contentTransition(.symbolEffect(.replace))
                }
                .frame(width: 34, height: 34)
                .frame(width: Theme.Size.minTap, height: Theme.Size.minTap)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(entry == nil ? "Mark reached: \(item.text)" : "Reached: \(item.text). Unmark")
        }
        .padding(.leading, Theme.Spacing.gutter)
        .padding(.trailing, Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.row)
        .background(Theme.surface)
        .overlay(alignment: .bottom) { Rectangle().fill(Theme.hairline).frame(height: 1) }
        .animation(Motion.quick, value: entry == nil)
    }
}
