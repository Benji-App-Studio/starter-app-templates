import SwiftUI

struct CardRow: View {
    let card: Card
    let algorithm: Algorithm
    let onEdit: () -> Void
    let onMove: () -> Void
    let onDelete: () -> Void

    private var dueText: String? {
        guard let due = card.due, !card.isFrozen else { return nil }
        if due <= .now { return "Due now" }
        return "Next in \(Scheduler.shortLabel(due.timeIntervalSinceNow))"
    }

    var body: some View {
        let status = card.status(for: algorithm)
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            Button(action: onEdit) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(card.front)
                        .font(Theme.Typeface.callout.weight(.medium))
                        .foregroundStyle(Theme.ink)
                        .lineLimit(2)
                    Text(card.back)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .lineLimit(2)
                    HStack(spacing: Theme.Spacing.xs) {
                        Circle().fill(status.color).frame(width: 8, height: 8)
                        Text(status.title(for: algorithm))
                        if card.isFrozen {
                            Label("Frozen", systemImage: "snowflake")
                        } else if let dueText {
                            Text("· \(dueText)")
                        }
                    }
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityHint("Edit card")

            Menu {
                Button("Edit", systemImage: "pencil", action: onEdit)
                Button("Move", systemImage: "arrow.right.doc.on.clipboard", action: onMove)
                Button(card.isFrozen ? "Unfreeze" : "Freeze", systemImage: "snowflake") { card.isFrozen.toggle() }
                Button("Delete", systemImage: "trash", role: .destructive, action: onDelete)
            } label: {
                Image(systemName: "ellipsis")
                    .font(.body.weight(.semibold))
                    .rotationEffect(.degrees(90))
                    .foregroundStyle(Theme.muted)
                    .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                    .contentShape(.rect)
            }
            .accessibilityLabel("Card options")
        }
        .padding(.leading, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
        .opacity(card.isFrozen ? 0.6 : 1)
        .haptic(.selection, trigger: card.isFrozen)
    }
}
