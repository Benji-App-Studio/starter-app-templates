import SwiftUI

/// The parent's first name and relationship to the baby.
struct ParentEditor: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var relationship: Relationship = .mother

    var body: some View {
        NavigationStack {
            Form {
                TextField("Your first name", text: $name)
                    .textContentType(.givenName)
                Picker("Relationship to baby", selection: $relationship) {
                    ForEach(Relationship.allCases) { Text($0.title).tag($0) }
                }
            }
            .scrollContentBackground(.hidden)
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
