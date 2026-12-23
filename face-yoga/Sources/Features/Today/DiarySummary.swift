import SwiftUI

/// What was logged in the skin diary for the day, or a prompt to log it.
struct DiarySummary: View {
    let entry: DiaryEntry?
    let onOpen: () -> Void

    private let columns = [GridItem(.adaptive(minimum: 62), spacing: Theme.Spacing.xs, alignment: .top)]

    var body: some View {
        if let entry, entry.isLogged {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                SectionHeader(title: "Skin Diary", actionTitle: "Edit", action: onOpen)
                if !entry.note.isEmpty {
                    Text(entry.note)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if entry.chosenOptions.isEmpty && entry.note.isEmpty {
                    Text("Saved with nothing picked.")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.muted)
                }
                LazyVGrid(columns: columns, alignment: .leading, spacing: Theme.Spacing.sm) {
                    ForEach(entry.chosenOptions) { option in
                        VStack(spacing: Theme.Spacing.xxs) {
                            IconWell(symbol: option.symbol, art: option.icon, tint: option.tint, size: 48)
                            Text(option.title)
                                .font(.caption)
                                .foregroundStyle(Theme.ink)
                                .multilineTextAlignment(.center)
                                .lineLimit(2, reservesSpace: true)
                        }
                        .frame(maxWidth: .infinity)
                        .accessibilityElement(children: .combine)
                    }
                }
            }
            .card()
        } else {
            VStack(spacing: Theme.Spacing.sm) {
                Image(systemName: "book.closed")
                    .font(.title2)
                    .foregroundStyle(Theme.accent)
                    .accessibilityHidden(true)
                Text("No skin diary for this day")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text("Note how your skin looks, your sleep and your routine. It takes under a minute.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
                PrimaryButton(title: "Log skin diary", action: onOpen)
                    .padding(.top, Theme.Spacing.xs)
            }
            .card(padding: Theme.Spacing.lg)
        }
    }
}
