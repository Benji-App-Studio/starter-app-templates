import SwiftUI

/// The parent's first name and what they are to the baby.
struct ParentEditor: View {
    private let model: AppModel
    @Environment(\.dismiss) private var dismiss
    @State private var name: String
    @State private var relationship: Relationship

    init(model: AppModel) {
        self.model = model
        _name = State(initialValue: model.parentName)
        _relationship = State(initialValue: model.relationship)
    }

    var body: some View {
        VStack(spacing: 0) {
            LogSheetHeader(title: "You", saveTitle: "Save", canSave: true, close: { dismiss() }, save: save)
            ScrollView {
                FormGroup {
                    FormField(label: "Your first name", text: $name, isName: true)
                    AccountMenuRow(title: "Your role", options: Relationship.allCases, label: \.title, selection: $relationship)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.xs)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .background(Theme.background)
        .presentationDetents([.medium, .large])
    }

    private func save() {
        model.parentName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        model.relationship = relationship
        dismiss()
    }
}
