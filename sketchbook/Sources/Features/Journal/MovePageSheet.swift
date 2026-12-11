import SwiftUI

/// Pick the journal a page moves to. It goes to the end.
struct MovePageSheet: View {
    let page: Page
    let journals: [Journal]
    let onMove: (Journal) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List(journals) { journal in
                Button { onMove(journal) } label: {
                    HStack(spacing: Theme.Spacing.md) {
                        JournalCover(coverID: journal.coverID, band: journal.band, width: 40)
                        Text(journal.title)
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                        Spacer()
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
            }
            .overlay {
                if journals.isEmpty {
                    ContentUnavailableView("No other journals", systemImage: "books.vertical", description: Text("Make another journal on Home to move pages into it."))
                }
            }
            .navigationTitle("Move page to")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
