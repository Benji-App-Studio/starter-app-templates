import SwiftData
import SwiftUI

/// The signed-in app: one timer screen, no tab bar. History and Settings open as sheets from the
/// glass toolbar buttons.
struct MainView: View {
    @State private var sheet: MainSheet?

    var body: some View {
        NavigationStack {
            TimerView()
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("History", systemImage: "clock.arrow.circlepath", action: showHistory)
                    }
                    ToolbarItem(placement: .principal) {
                        TimelineView(.everyMinute) { context in
                            Text(FastFormat.longDay(context.date))
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.muted)
                                .lineLimit(1)
                        }
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Settings", systemImage: "gearshape", action: showSettings)
                    }
                }
                .navigationBarTitleDisplayMode(.inline)
        }
        .sheet(item: $sheet) { sheet in
            switch sheet {
            case .history: HistoryView()
            case .settings: SettingsView()
            }
        }
    }

    private func showHistory() {
        sheet = .history
    }

    private func showSettings() {
        sheet = .settings
    }
}
