import SwiftUI

/// The parent's first name and relationship to the baby, as paper fields like onboarding.
struct ParentEditor: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var relationship: Relationship = .mother

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.md) {
                    FloatingTextField(label: "Your first name", text: $name)
                    FormGroup {
                        AccountMenuRow(title: "Relationship to baby", options: Relationship.allCases, label: \.title, selection: $relationship)
                    }
                }
                .padding(Theme.Spacing.gutter)
            }
            .scrollBounceBehavior(.basedOnSize)
            .background(Theme.background)
            .navigationTitle("You")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        model.parentName = name.trimmingCharacters(in: .whitespaces)
                        model.relationship = relationship
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium])
        .onAppear {
            name = model.parentName
            relationship = model.relationship
        }
    }
}
