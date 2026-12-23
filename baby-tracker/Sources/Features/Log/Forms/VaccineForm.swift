import SwiftUI

/// The date and the vaccines given that day, picked on a list pushed inside the sheet.
struct VaccineForm: View {
    @Bindable var draft: LogDraft
    @State private var picking = false

    var body: some View {
        FormGroup {
            LogDateRow(label: "Date", date: $draft.start, components: .date)
            ValueRow(label: "Vaccines", value: draft.tags.isEmpty ? nil : "Edit") { picking = true }
            ForEach(draft.tags, id: \.self) { vaccine in
                RemovableRow(title: vaccine) { draft.tags.removeAll { $0 == vaccine } }
            }
        }
        .animation(Motion.card, value: draft.tags)
        .navigationDestination(isPresented: $picking) {
            PickList(title: draft.kind.title, tint: draft.kind.tint, addPrompt: "Add Vaccine", section: "Vaccines",
                     items: HealthConfig.vaccines.map { PickItem(name: $0.short, detail: $0.name) },
                     selection: $draft.tags,
                     footnote: "Follow the schedule your pediatrician gives you.")
        }
    }
}
