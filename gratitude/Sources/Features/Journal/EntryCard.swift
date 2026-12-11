import SwiftUI

/// One entry in the list: its paper colour, date, prompt, the start of the text and the first photo.
struct EntryCard: View {
    let entry: JournalEntry

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                HStack(spacing: Theme.Spacing.xs) {
                    Text(entry.date.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated)))
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.secondary)
                    if entry.challengeDay != nil {
                        Label("Challenge", systemImage: "trophy")
                            .font(Theme.Typeface.label)
                            .foregroundStyle(Theme.accent)
                    }
                }
                Text(entry.prompt)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                if !entry.text.isEmpty {
                    Text(entry.text)
                        .font(Theme.Typeface.page)
                        .foregroundStyle(Theme.secondary)
                        .multilineTextAlignment(.leading)
                        .lineLimit(3)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if let photo = entry.sortedPhotos.first {
                PhotoView(data: photo.data, maxPixel: 240)
                    .frame(width: 72, height: 72)
                    .clipShape(.rect(cornerRadius: Theme.Radius.chip))
                    .overlay(alignment: .bottomTrailing) {
                        if entry.photos.count > 1 {
                            Text("+\(entry.photos.count - 1)")
                                .font(Theme.Typeface.label)
                                .foregroundStyle(.white)
                                .padding(.horizontal, Theme.Spacing.xxs + 2)
                                .background(.black.opacity(0.5), in: .capsule)
                                .padding(Theme.Spacing.xxs)
                        }
                    }
            }
        }
        .padding(Theme.Spacing.md)
        .background(Theme.Pastel.at(entry.paper), in: .rect(cornerRadius: Theme.Radius.card))
        .contentShape(.rect(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens the entry")
    }
}
