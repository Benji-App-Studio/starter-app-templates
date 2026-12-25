import SwiftUI

/// History opened from Profile as a sheet with a close button. The sheet has its own navigation
/// stack: without one the rows (workout, record) are links with nowhere to open. It closes itself
/// if something inside switches tabs.
struct HistorySheet: View {
    @Environment(Navigator.self) private var navigator
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            HistoryView()
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Close history", systemImage: "xmark", action: close)
                    }
                }
        }
        .onChange(of: navigator.tab) { dismiss() }
        .onChange(of: navigator.showsWorkout) { _, showing in if showing { dismiss() } }
    }

    private func close() {
        dismiss()
    }
}
