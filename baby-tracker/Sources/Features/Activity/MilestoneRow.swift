import SwiftUI

/// One milestone: a check / plus toggle, the text, and "Age 9m 3d" once reached. Tap the text to edit the date.
struct MilestoneRow: View {
    let item: Milestone
    let entry: LogEntry?
    let birthDate: Date?
    let toggle: () -> Void
    let open: (LogEntry) -> Void

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            Button(action: toggle) {
                Image(systemName: entry == nil ? "plus.circle" : "checkmark.circle.fill")
                    .font(.title2)
                    .foregroundStyle(entry == nil ? Theme.muted : Theme.accent)
                    .contentTransition(.symbolEffect(.replace))
                    .frame(width: Theme.Size.minTap, height: Theme.Size.minTap)
            }
            .accessibilityLabel(entry == nil ? "Mark reached: \(item.text)" : "Reached: \(item.text). Unmark")
            Button {
                if let entry { open(entry) } else { toggle() }
            } label: {
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.text)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.leading)
                    if let entry, let birthDate {
                        Text(Format.ageShort(birth: birthDate, at: entry.start))
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.accent)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, Theme.Spacing.sm)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityHidden(true)
        }
        .padding(.horizontal, Theme.Spacing.xs)
        .animation(Motion.quick, value: entry == nil)
    }
}
