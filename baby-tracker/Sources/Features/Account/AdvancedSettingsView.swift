import SwiftData
import SwiftUI

/// Delete all data, and in debug builds the sample data and reset rows.
struct AdvancedSettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @State private var notice: Notice?
    @State private var confirmsDelete = false
    @State private var confirmsReset = false

    var body: some View {
        AccountPage(title: "Advanced settings") {
            FormGroup {
                Button { confirmsDelete = true } label: { AccountActionLabel(title: "Delete all data", role: .destructive) }
                    .buttonStyle(PressStyle())
                    .confirmationDialog("Delete all data?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                        Button("Delete everything", role: .destructive) { deleteAll(resetMock: false) }
                    } message: {
                        Text("Removes every baby, entry, photo and reminder from this iPhone and starts over. This can't be undone.")
                    }
            }
            .padding(.top, Theme.Spacing.md)
            AccountFootnote(text: "Everything is stored only on this iPhone. Nothing is sent to a server.")

            #if DEBUG
            AccountSectionTitle(text: "Development")
            FormGroup {
                Button {
                    SampleData.load(into: context, model: model)
                    notice = Notice(title: "Sample data loaded", message: "Two weeks of feeds, sleep, diapers and more for a sample baby.")
                } label: {
                    AccountActionLabel(title: "Load sample data")
                }
                Button { confirmsReset = true } label: { AccountActionLabel(title: "Reset app", role: .destructive) }
                    .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
                        Button("Reset", role: .destructive) { deleteAll(resetMock: true) }
                    } message: {
                        Text("Clears all data, onboarding, the trial and the mock subscription.")
                    }
            }
            .buttonStyle(PressStyle())
            #endif
        }
        .noticeAlert($notice)
    }

    private func deleteAll(resetMock: Bool) {
        try? context.delete(model: LogEntry.self)
        try? context.delete(model: Baby.self)
        try? context.delete(model: Reminder.self)
        try? context.save()
        Notifications.removeEverything()
        let entitled = model.entitled
        if resetMock { store.resetMock() }
        model.reset()
        // Deleting data never cancels a subscription; only the debug reset clears the mock purchase.
        if !resetMock { model.entitled = entitled }
    }
}
