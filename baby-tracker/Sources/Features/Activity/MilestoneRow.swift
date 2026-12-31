import SwiftUI

/// One milestone: the text in serif, "Age 9m 3d" once reached, and a round mark that toggles it.
/// Tap a reached milestone's text to change its date or add a note.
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
                    if let entry, let birthDate {
                        Text(Format.ageShort(birth: birthDate, at: entry.start))
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                    }
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, Theme.Spacing.sm)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityHidden(entry == nil)
            .accessibilityHint("Opens the entry")
            Button(action: toggle) {
                PickMark(isOn: entry != nil, openSymbol: "plus")
                    .frame(width: Theme.Size.minTap, height: Theme.Size.minTap)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(entry == nil ? "Mark reached: \(item.text)" : "Reached: \(item.text). Unmark")
        }
        .padding(.leading, Theme.Spacing.lg)
        .padding(.trailing, Theme.Spacing.xs)
        .frame(minHeight: Theme.Size.row)
        .animation(Motion.card, value: entry == nil)
    }
}
