import SwiftUI

/// The latest entries of today, newest first, with the way to all of them.
struct TodayList: View {
    private static let shown = 5

    let entries: [LogEntry]
    @Environment(Navigator.self) private var navigator

    var body: some View {
        ListSection(title: "Today") {
            ForEach(entries.prefix(Self.shown)) { entry in
                TimelineRow(entry: entry) { navigator.edit(entry) }
            }
            if entries.count > Self.shown {
                Button { navigator.tab = .history } label: {
                    MoreLabel(title: "All \(entries.count) in History")
                }
                .buttonStyle(PressStyle())
            }
        }
    }
}
