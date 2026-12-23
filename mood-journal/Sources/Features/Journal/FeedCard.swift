import SwiftUI

/// One card in the journal feed, with a ••• button that opens Edit and Delete as an action sheet.
struct FeedCard: View {
    let item: FeedItem
    let edit: () -> Void
    let delete: () -> Void
    @State private var showsActions = false

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            switch item {
            case .mood(let checkIn): mood(checkIn)
            case .journal(let entry): journal(entry)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
        .overlay(alignment: .topTrailing) { more }
        .contextMenu {
            Button("Edit", systemImage: "pencil", action: edit)
            Button("Delete", systemImage: "trash", role: .destructive, action: delete)
        }
        .confirmationDialog("Entry", isPresented: $showsActions, titleVisibility: .hidden) {
            Button("Edit", action: edit)
            Button("Delete", role: .destructive, action: delete)
            Button("Cancel", role: .cancel) {}
        }
    }

    private var more: some View {
        Button { showsActions = true } label: {
            Image(systemName: "ellipsis")
                .font(.system(.footnote, weight: .bold))
                .foregroundStyle(Theme.secondary.opacity(0.6))
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .padding(Theme.Spacing.xxs)
        .accessibilityLabel("More")
    }

    @ViewBuilder
    private func mood(_ checkIn: CheckIn) -> some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            Image(checkIn.moodValue.image)
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.feedFace, height: Theme.Size.feedFace)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(checkIn.date, format: .dateTime.hour().minute())
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                Text(checkIn.moodValue.word)
                    .font(Theme.Typeface.section)
                    .foregroundStyle(Theme.ink)
                if !checkIn.activities.isEmpty {
                    HStack(spacing: Theme.Spacing.xxs + 2) {
                        ForEach(checkIn.activities.compactMap(Activity.named), id: \.id) { activity in
                            ActivityBadge(activity: activity, size: Theme.Size.activitySmall)
                                .accessibilityLabel(activity.title)
                        }
                    }
                    .padding(.top, Theme.Spacing.xxs)
                }
                if !checkIn.feelings.isEmpty {
                    ScrollView(.horizontal) {
                        HStack(spacing: Theme.Spacing.xxs + 2) {
                            ForEach(checkIn.feelings, id: \.self) { TagPill(text: $0) }
                        }
                    }
                    .scrollIndicators(.hidden)
                    .padding(.top, Theme.Spacing.xxs)
                }
            }
            .padding(.trailing, Theme.Size.tapTarget - Theme.Spacing.sm)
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
                .frame(height: Theme.Size.photo - 30)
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
            Spacer(minLength: Theme.Size.tapTarget)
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
