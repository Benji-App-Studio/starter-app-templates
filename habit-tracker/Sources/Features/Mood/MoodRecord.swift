import SwiftUI

/// One logged mood: the face, when, why, and a menu to delete it.
struct MoodRecord: View {
    let entry: MoodEntry
    let delete: () -> Void

    private var reasons: String { (entry.feelings + entry.impacts).joined(separator: ", ") }

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            StampIcon(icon: entry.mood.asset, ink: entry.mood.ink, size: 42)
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.mood.title)
                    .font(Theme.Typeface.name)
                    .foregroundStyle(Theme.ink)
                Text(entry.date.formatted(.dateTime.weekday().month().day().hour().minute()))
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                if !reasons.isEmpty {
                    Text(reasons)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.ink)
                }
                if !entry.note.isEmpty {
                    Text(entry.note)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
            Menu("More", systemImage: "ellipsis") {
                Button("Delete", systemImage: "trash", role: .destructive, action: delete)
            }
            .labelStyle(.iconOnly)
            .foregroundStyle(Theme.secondary)
            .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
        }
        .padding(.vertical, Theme.Spacing.sm)
    }
}
