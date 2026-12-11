import SwiftUI

/// Finds journals by title and pages by their prompt or exercise.
struct SearchSheet: View {
    let journals: [Journal]
    let onOpen: (Journal, Int) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""

    private struct Hit: Identifiable {
        let journal: Journal
        let pageIndex: Int
        let title: String
        let detail: String
        var id: String { "\(journal.id)-\(pageIndex)-\(title)" }
    }

    private var hits: [Hit] {
        let needle = query.trimmingCharacters(in: .whitespaces)
        guard !needle.isEmpty else { return [] }
        var results: [Hit] = []
        for journal in journals {
            if journal.title.localizedStandardContains(needle) {
                results.append(Hit(journal: journal, pageIndex: 0, title: journal.title, detail: "Journal"))
            }
            for (offset, page) in journal.sortedPages.enumerated() {
                let text = page.prompt ?? TutorialConfig.step(page.tutorialStepID)?.title
                if let text, text.localizedStandardContains(needle) {
                    results.append(Hit(journal: journal, pageIndex: offset, title: text, detail: "\(journal.title) · page \(offset + 1)"))
                }
            }
        }
        return results
    }

    var body: some View {
        NavigationStack {
            List(hits) { hit in
                Button { onOpen(hit.journal, hit.pageIndex) } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(hit.title)
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                        Text(hit.detail)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
            }
            .overlay {
                if query.isEmpty {
                    ContentUnavailableView("Search your journals", systemImage: "magnifyingglass", description: Text("Find a journal by name, or a page by its prompt."))
                } else if hits.isEmpty {
                    ContentUnavailableView.search(text: query)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Journals and prompts")
            .navigationTitle("Search")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
