import SwiftData
import SwiftUI

/// "Create a post" for the Circle: a title, a text and a category.
struct PostFlow: View {
    @Environment(Router.self) private var router
    @Environment(Celebrations.self) private var celebrations
    @Environment(\.modelContext) private var context
    @State private var title = ""
    @State private var text = ""
    @State private var category: CircleCategory?
    @State private var failed = false
    @State private var published = 0
    @FocusState private var focus: Field?

    private enum Field { case title, text }

    var body: some View {
        FlowPage(title: "Create a post", leading: .close, onLeading: router.close, buttonTitle: "Publish",
                 canContinue: canPublish, onContinue: publish) {
            TextField("Title", text: $title)
                .font(Theme.Typeface.heading)
                .focused($focus, equals: .title)
                .submitLabel(.next)
                .onSubmit { focus = .text }
                .card(padding: Theme.Spacing.md)
            TextField("What would you like to share?", text: $text, axis: .vertical)
                .lineLimit(4...10)
                .font(Theme.Typeface.body)
                .focused($focus, equals: .text)
                .card(padding: Theme.Spacing.md)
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
        .sensoryFeedback(.success, trigger: published)
    }

    private var trimmedTitle: String { title.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var trimmedText: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var canPublish: Bool { !trimmedTitle.isEmpty && !trimmedText.isEmpty && category != nil }

    private func publish() {
        guard let category else { return }
        do {
            try LocalCommunityService(context: context).publish(title: trimmedTitle, body: trimmedText, category: category)
            TrophyAwarder.award(.shareExperience, in: context, celebrations: celebrations)
            published += 1
            router.finish()
        } catch {
            failed = true
        }
    }
}
