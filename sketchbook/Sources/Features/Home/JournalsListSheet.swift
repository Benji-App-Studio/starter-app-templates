import SwiftUI

/// "Your journals": every journal on the shelf as a list, for when the shelf gets long.
struct JournalsListSheet: View {
    let journals: [Journal]
    let isUnlocked: Bool
    let onOpen: (Journal) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List(journals) { journal in
                Button { onOpen(journal) } label: {
                    HStack(spacing: Theme.Spacing.md) {
                        JournalCover(coverID: journal.coverID, band: journal.band, isLocked: journal.isPrivate && !isUnlocked, width: 48)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(journal.title)
                                .font(Theme.Typeface.headline)
                                .foregroundStyle(Theme.ink)
                            Text(detail(journal))
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.secondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(Theme.Typeface.caption.weight(.semibold))
                            .foregroundStyle(Theme.muted)
                    }
                    .padding(.vertical, Theme.Spacing.xxs)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Your journals")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func detail(_ journal: Journal) -> String {
        var parts = [journal.pages.count == 1 ? "1 page" : "\(journal.pages.count) pages"]
        if journal.isPrivate { parts.append("Private") }
        if journal.kind == .workbook { parts.append("Workbook") }
        return parts.joined(separator: " · ")
    }
}
