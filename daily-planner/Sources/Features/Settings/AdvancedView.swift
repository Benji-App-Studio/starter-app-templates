import SwiftData
import SwiftUI

/// First day of the week, and Reset App.
struct AdvancedView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @State private var confirmsReset = false

    var body: some View {
        @Bindable var model = model
        List {
            Section {
                Picker(selection: $model.firstWeekday) {
                    Text("Sunday").tag(1)
                    Text("Monday").tag(2)
                    Text("Saturday").tag(7)
                } label: {
                    SettingsLabel(title: "First day of the week", symbol: "calendar", color: .teal)
                }
            }
            Section {
                Button(role: .destructive) { confirmsReset = true } label: {
                    Label("Reset App", systemImage: "arrow.counterclockwise")
                        .foregroundStyle(Theme.danger)
                }
            } footer: {
                Text("Erases every task and setting and starts \(AppConfig.name) from the beginning.")
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle("Advanced")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.selection, trigger: model.firstWeekday)
        .confirmationDialog("Reset Dayline?", isPresented: $confirmsReset, titleVisibility: .visible) {
            Button("Erase Everything", role: .destructive) {
                TaskActions.deleteAll(context: context)
                store.resetMock()
                model.reset()
            }
        } message: {
            Text("All tasks and settings are erased. This cannot be undone.")
        }
    }
}
