import SwiftUI

/// One card in the journal feed, with a ••• menu for Edit and Delete.
struct FeedCard: View {
    let item: FeedItem
    let edit: () -> Void
    let delete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            switch item {
            case .mood(let checkIn): mood(checkIn)
            case .journal(let entry): journal(entry)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
        .contextMenu {
            Button("Edit", systemImage: "pencil", action: edit)
            Button("Delete", systemImage: "trash", role: .destructive, action: delete)
        }
    }

    private var menu: some View {
        Menu {
            Button("Edit", systemImage: "pencil", action: edit)
            Button("Delete", systemImage: "trash", role: .destructive, action: delete)
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(.body, weight: .bold))
                .foregroundStyle(Theme.secondary)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .accessibilityLabel("More")
    }

    @ViewBuilder
    private func mood(_ checkIn: CheckIn) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(checkIn.moodValue.image)
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.feedFace, height: Theme.Size.feedFace)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(checkIn.moodValue.word)
                    .font(Theme.Typeface.section)
                    .foregroundStyle(Theme.ink)
                Text(checkIn.date, format: .dateTime.hour().minute())
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            Spacer()
            menu
        }
        if !checkIn.activities.isEmpty {
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(checkIn.activities.compactMap(Activity.named), id: \.id) { activity in
                    Image(systemName: activity.symbol)
                        .font(.footnote)
                        .foregroundStyle(Theme.Tint.skyInk)
                        .frame(width: Theme.Size.smallIcon, height: Theme.Size.smallIcon)
                        .background(Theme.Tint.sky, in: .circle)
                        .accessibilityLabel(activity.title)
                }
            }
        }
        if !checkIn.feelings.isEmpty {
            FlowLayout(spacing: Theme.Spacing.xs) {
                ForEach(checkIn.feelings, id: \.self) { TagPill(text: $0) }
            }
        }
        if !checkIn.note.isEmpty {
            Text(checkIn.note)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
        }
        if let data = checkIn.photo, let image = UIImage(data: data) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: 180)
                .clipShape(.rect(cornerRadius: Theme.Radius.small))
                .accessibilityLabel("Photo")
        }
    }

    @ViewBuilder
    private func journal(_ entry: JournalEntry) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: entry.kind.symbol)
                .foregroundStyle(entry.kind.ink)
                .frame(width: Theme.Size.icon, height: Theme.Size.icon)
                .background(entry.kind.tint, in: .circle)
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.kind.title)
                    .font(Theme.Typeface.section)
                    .foregroundStyle(Theme.ink)
                Text(entry.date, format: .dateTime.hour().minute())
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            Spacer()
            menu
        }
        ForEach(Array(zip(entry.kind.prompts, entry.answers)).filter { !$0.1.isEmpty }, id: \.0) { prompt, answer in
            VStack(alignment: .leading, spacing: 2) {
                Text(prompt)
                    .font(Theme.Typeface.captionBold)
                    .foregroundStyle(Theme.secondary)
                Text(answer)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
            }
        }
    }
}
