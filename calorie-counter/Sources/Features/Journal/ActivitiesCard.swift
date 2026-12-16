import SwiftUI

/// Activities added today and the "Add an activity" pill.
struct ActivitiesCard: View {
    let logs: [ActivityLog]
    let onAdd: () -> Void
    let onDelete: (ActivityLog) -> Void

    var body: some View {
        let burned = logs.reduce(0) { $0 + $1.calories }
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack {
                Text("Activities")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Spacer()
                if burned > 0 {
                    Text("\(burned) Cal burned")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.body)
                        .monospacedDigit()
                }
            }
            ForEach(logs) { log in
                HStack(spacing: Theme.Spacing.sm) {
                    Image(systemName: "figure.run")
                        .font(.title3)
                        .foregroundStyle(Theme.leaf)
                        .frame(width: 36, height: 36)
                        .background(Theme.surface, in: .circle)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(log.minutes) min of \(log.name)")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                        Text("\(log.calories) Cal")
                            .font(Theme.Typeface.bodyBold)
                            .foregroundStyle(Theme.ink)
                            .monospacedDigit()
                    }
                    Spacer()
                    Text("Added manually")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
                .accessibilityElement(children: .combine)
                .contextMenu {
                    Button("Delete", systemImage: "trash", role: .destructive) { onDelete(log) }
                }
                .accessibilityAction(named: "Delete") { onDelete(log) }
            }
        }
        .padding(Theme.Spacing.md)
        .padding(.bottom, Theme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.card))
        // The pill sits across the card's bottom edge, half in, half out.
        .overlay(alignment: .bottom) {
            Button("Add an activity", systemImage: "plus", action: onAdd)
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.onButton)
                .buttonStyle(PillButtonStyle(fill: Theme.button, horizontalPadding: Theme.Spacing.lg))
                .offset(y: Theme.Size.target / 2)
        }
        .padding(.bottom, Theme.Size.target / 2)
    }
}
