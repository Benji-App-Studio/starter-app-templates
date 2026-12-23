import SwiftData
import SwiftUI

/// Add or edit a child: name, born or due, date, sex, first baby. Deleting a child removes their entries.
struct ChildEditor: View {
    let baby: Baby?
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(AppModel.self) private var model
    @State private var form = BabyFormState()
    @State private var confirmsDelete = false
    @State private var deleted = false

    var body: some View {
        NavigationStack {
            ScrollView {
                BabyFormFields(form: $form)
                    .padding(Theme.Spacing.gutter)
                if baby != nil {
                    Button(role: .destructive) { confirmsDelete = true } label: {
                        Text("Delete \(form.name.isEmpty ? "child" : form.name)")
                            .frame(minHeight: Theme.Size.minTap)
                            .contentShape(.rect)
                    }
                }
            }
            .background(Theme.background)
            .navigationTitle(baby == nil ? "Add Child" : "Edit Child")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save).disabled(!form.isValid)
                }
            }
            .confirmationDialog("Delete this child?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                Button("Delete", role: .destructive, action: delete)
            } message: {
                Text("Their entries and reminders are deleted too. This can't be undone.")
            }
        }
        .onAppear { if let baby { form = BabyFormState(baby: baby) } }
        .sensoryFeedback(.warning, trigger: deleted) { _, new in new }
    }

    private func save() {
        if let baby {
            form.apply(to: baby)
        } else {
            let created = form.makeBaby()
            context.insert(created)
            model.selectedProfile = created.id
        }
        try? context.save()
        dismiss()
    }

    private func delete() {
        guard let baby else { return }
        deleted = true
        let id = baby.id
        try? context.delete(model: LogEntry.self, where: #Predicate { $0.profileID == id })
        try? context.delete(model: Reminder.self, where: #Predicate { $0.profileID == id })
        context.delete(baby)
        try? context.save()
        if model.selectedProfile == id { model.selectedProfile = nil }
        dismiss()
    }
}
