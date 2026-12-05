import SwiftData
import SwiftUI

/// Add someone from the book: a name, what else they go by, whether they lead the story, and a
/// line to remember them by.
struct CharacterSheet: View {
    let book: Book
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var alias = ""
    @State private var role: CharacterRole = .main
    @State private var about = ""
    @State private var saves = 0
    @FocusState private var isTyping: Bool

    private var isValid: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            SheetHeader(title: "Add character") { dismiss() }
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    FormField(title: "Name", text: $name)
                        .focused($isTyping)
                    FormField(title: "Alias", text: $alias)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        SectionLabel(title: "Character type")
                        HStack(spacing: Theme.Spacing.xs) {
                            ForEach(CharacterRole.allCases) { option in
                                Chip(title: option.title, isSelected: role == option) { role = option }
                            }
                        }
                    }
                    TextField("Description", text: $about, axis: .vertical)
                        .lineLimit(3...8)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .padding(Theme.Spacing.md)
                        .background(Theme.well, in: .rect(cornerRadius: Theme.Radius.control))
                }
                .padding(.horizontal, Theme.Spacing.gutter)
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollBounceBehavior(.basedOnSize)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PrimaryButton(title: "Save", isEnabled: isValid) {
                let person = BookCharacter(
                    book: nil, name: name.trimmingCharacters(in: .whitespaces),
                    alias: alias.trimmingCharacters(in: .whitespaces), role: role,
                    about: about.trimmingCharacters(in: .whitespacesAndNewlines)
                )
                context.insert(person)
                book.characters.append(person)
                saves += 1
                dismiss()
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.sm)
            .background(Theme.surface)
        }
        .background(Theme.surface.ignoresSafeArea())
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .dynamicTypeSize(...Theme.typeLimit)
        .sensoryFeedback(.selection, trigger: role)
        .sensoryFeedback(.success, trigger: saves)
        .onAppear { isTyping = true }
    }
}
