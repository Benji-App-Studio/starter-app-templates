import SwiftData
import SwiftUI

/// Add or edit a child: name, born or on the way, and the date. Deleting a child removes their entries.
struct ChildEditor: View {
    private let baby: Baby?
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(AppModel.self) private var model
    @State private var form: BabyFormState
    @State private var confirmsDelete = false
    @State private var deleted = false

    init(baby: Baby?) {
        self.baby = baby
        _form = State(initialValue: baby.map(BabyFormState.init) ?? BabyFormState())
    }

    var body: some View {
        VStack(spacing: 0) {
            LogSheetHeader(title: baby == nil ? "Add child" : "Edit child", saveTitle: "Save", canSave: form.isValid,
                           close: { dismiss() }, save: save)
            ScrollView {
                VStack(spacing: Theme.Spacing.xl) {
                    BabyFormFields(form: $form)
                    if baby != nil { deleteButton }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.xs)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)
        }
        .background(Theme.background)
        .sensoryFeedback(.warning, trigger: deleted) { _, new in new }
    }

    private var deleteButton: some View {
        Button(role: .destructive) { confirmsDelete = true } label: {
            Text("Delete \(form.trimmedName.isEmpty ? "child" : form.trimmedName)")
                .font(Theme.Typeface.body.weight(.medium))
                .foregroundStyle(Theme.destructive)
                .frame(minHeight: Theme.Size.minTap)
                .contentShape(.rect)
        }
        .confirmationDialog("Delete this child?", isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive, action: delete)
        } message: {
            Text("Their entries and reminders are deleted too. This can't be undone.")
        }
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
        ReminderScheduler.refresh(context: context, model: model)
        dismiss()
    }

    private func delete() {
        guard let baby else { return }
        deleted = true
        let id = baby.id
        LogBook.erase(id, context: context, model: model)
        context.delete(baby)
        try? context.save()
        if model.selectedProfile == id { model.selectedProfile = nil }
        dismiss()
    }
}
