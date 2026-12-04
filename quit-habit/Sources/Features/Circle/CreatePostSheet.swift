import SwiftData
import SwiftUI

/// Title, text and a category, then Publish.
struct CreatePostSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    let onPublished: () -> Void
    @State private var title = ""
    @State private var text = ""
    @State private var category: CircleCategory?
    @State private var failed = false

    var body: some View {
        FlowPage(title: "Create a post", leading: .cancel, onLeading: close, buttonTitle: "Publish",
                 canContinue: canPublish, onContinue: publish) {
            TextField("Title", text: $title)
                .font(Theme.Typeface.heading)
                .card(padding: Theme.Spacing.sm)
            TextField("What would you like to share?", text: $text, axis: .vertical)
                .lineLimit(4...10)
                .font(Theme.Typeface.body)
                .card(padding: Theme.Spacing.sm)
            FlowQuestion(text: "Category")
            WrapLayout(spacing: Theme.Spacing.xs) {
                ForEach(CircleCategory.allCases) { item in
                    ChoiceChip(title: item.title, isSelected: category == item) { category = item }
                }
            }
            .sensoryFeedback(.selection, trigger: category)
            if failed {
                FieldMessage(text: DataStore.saveFailedMessage, isProblem: true)
            }
        }
    }

    private var canPublish: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && category != nil
    }

    private func publish() {
        do {
            try LocalCommunityService(context: context).publish(
                title: title.trimmingCharacters(in: .whitespacesAndNewlines),
                body: text.trimmingCharacters(in: .whitespacesAndNewlines),
                category: category ?? .journey)
            onPublished()
            dismiss()
        } catch {
            failed = true
        }
    }

    private func close() {
        dismiss()
    }
}
