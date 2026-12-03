import SwiftUI

/// Activities added today and the "Add an activity" pill.
struct ActivitiesCard: View {
    let logs: [ActivityLog]
    let onAdd: () -> Void
    let onDelete: (ActivityLog) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Activities")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            ForEach(logs) { log in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(log.minutes) min of \(log.name)")
                            .font(Theme.Typeface.callout.weight(.semibold))
                            .foregroundStyle(Theme.ink)
                        Text("Added by hand")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                    }
                    Spacer()
                    Text("\(log.calories) Cal")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.body)
                        .monospacedDigit()
                }
                .contextMenu {
                    Button("Delete", systemImage: "trash", role: .destructive) { onDelete(log) }
                }
                .accessibilityAction(named: "Delete") { onDelete(log) }
            }
            Button("Add an activity", systemImage: "plus", action: onAdd)
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.target)
                .background(Theme.surface, in: .capsule)
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.card))
    }
}
