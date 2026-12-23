import SwiftUI

/// Symptoms, triggers or medication as a grid. Medication opens the dose sheet.
struct ItemStep: View {
    let kind: ItemKind
    @Bindable var draft: LogDraft
    @State private var dosing: ItemRef?

    var body: some View {
        StepPage(question: kind.question, hint: kind.hint) {
            ItemGrid(kind: kind, draft: draft) { dosing = $0 }
            if kind == .medication {
                InfoNote(text: "This is a record of what you took. \(AppConfig.name) does not suggest medicines or doses; ask your doctor or pharmacist.",
                         symbol: "info.circle")
            }
        }
        .sheet(item: $dosing) { item in
            DoseSheet(item: item, draft: draft)
                .presentationDetents([.medium])
        }
    }
}
