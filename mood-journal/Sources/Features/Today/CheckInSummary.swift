import SwiftUI

/// The saved day as a page: the tags in the mood's colour, the line in the serif, when it was saved.
struct CheckInSummary: View {
    let checkIn: CheckIn

    var body: some View {
        let tint = Theme.mood(checkIn.mood)
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            if !checkIn.tags.isEmpty {
                FlowLayout(spacing: Theme.Spacing.xs) {
                    ForEach(checkIn.tags, id: \.self) { tag in
                        TagChipLabel(label: tag, symbol: JournalConfig.symbol(forTag: tag), tint: tint)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Tags: \(checkIn.tags.formatted(.list(type: .and)))")
            }
            if !checkIn.note.isEmpty {
                Text(checkIn.note)
                    .font(Theme.Typeface.journal)
                    .foregroundStyle(Theme.ink)
                    .lineSpacing(Theme.Spacing.xxs)
                    .padding(.leading, Theme.Spacing.md)
                    .overlay(alignment: .leading) {
                        Capsule()
                            .fill(tint)
                            .frame(width: Theme.Size.progressHeight)
                    }
            }
            Text(savedLine)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var savedLine: String {
        let kind = checkIn.noteKind == .gratitude ? "Gratitude" : "Note"
        return "\(kind), saved at \(checkIn.updatedAt.formatted(date: .omitted, time: .shortened))"
    }
}
