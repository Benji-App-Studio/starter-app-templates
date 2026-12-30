import SwiftData
import SwiftUI

/// Delete logged data, after a confirmation that says what goes and what stays.
struct SettingsDataGroup: View {
    @Environment(\.modelContext) private var context
    @Environment(AppModel.self) private var model
    @Environment(CloudCurtain.self) private var curtain
    @Environment(Celebrations.self) private var celebrations
    @State private var confirmsClear = false
    @State private var notice: Notice?

    var body: some View {
        SettingsGroup(title: "Data") {
            SettingsButtonRow(symbol: "trash", title: "Delete my data", accessory: nil, isDestructive: true, showsDivider: false, action: askClear)
                .confirmationDialog("Delete your data?", isPresented: $confirmsClear, titleVisibility: .visible) {
                    Button("Delete", role: .destructive, action: clearData)
                } message: {
                    Text("Every check-in, craving, memory, challenge, trophy and post is removed. This cannot be undone. Your profile and settings stay.")
                }
        }
        .noticeAlert($notice)
    }

    private func askClear() {
        confirmsClear = true
    }

    private func clearData() {
        curtain.change {
            do {
                try DataStore.clearAll(in: context)
                model.markGoalsSeen(in: context)
                celebrations.clear()
            } catch {
                context.rollback()
                notice = Notice(title: "Nothing was deleted", message: DataStore.saveFailedMessage)
            }
        }
    }
}
