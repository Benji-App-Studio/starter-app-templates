import SwiftData
import SwiftUI

/// Delete counter data, after a confirmation that says what goes and what stays.
struct SettingsDataGroup: View {
    @Environment(\.modelContext) private var context
    @State private var confirmsClear = false
    @State private var notice: Notice?

    var body: some View {
        SettingsGroup(title: "Data") {
            SettingsButtonRow(symbol: "trash", title: "Delete counter data", accessory: nil, isDestructive: true, showsDivider: false, action: askClear)
                .confirmationDialog("Delete counter data?", isPresented: $confirmsClear, titleVisibility: .visible) {
                    Button("Delete", role: .destructive, action: clearData)
                } message: {
                    Text("Every attempt and craving is removed, along with History and the running counter. This cannot be undone. Your settings stay.")
                }
        }
        .noticeAlert($notice)
    }

    private func askClear() {
        confirmsClear = true
    }

    private func clearData() {
        do {
            try CounterStore.clearAll(in: context)
        } catch {
            notice = Notice(title: "Nothing was deleted", message: CounterStore.saveFailedMessage)
        }
    }
}
