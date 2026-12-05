import SwiftData
import SwiftUI

/// Medical and vaccine entries grouped by date, with a switch between the two and an Add button.
struct HealthListView: View {
    @State var kind: LogKind
    let profileID: UUID
    @Environment(AppModel.self) private var model
    @Query(sort: \LogEntry.start, order: .reverse) private var all: [LogEntry]
    @State private var route: LogRoute?

    private var entries: [LogEntry] { all.filter { $0.profileID == profileID && $0.kind == kind } }

    private var days: [(day: Date, entries: [LogEntry])] {
        let groups = Dictionary(grouping: entries) { Calendar.current.startOfDay(for: $0.start) }
        return groups.keys.sorted(by: >).map { ($0, groups[$0] ?? []) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                SegmentedPicker(options: [(LogKind.medical, "Medical"), (LogKind.vaccine, "Vaccine")], selection: $kind)
                if entries.isEmpty {
                    EmptyNote(icon: kind.icon, title: "No \(kind.title.lowercased()) entries yet",
                              message: kind == .vaccine ? "Save the vaccines from each visit to keep them in one place." : "Log temperatures and medicine doses here.")
                        .cardSurface()
                } else {
                    ForEach(days, id: \.day) { group in
                        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                            Text(Format.day(group.day))
                                .font(Theme.Typeface.headline)
                                .foregroundStyle(Theme.ink)
                            VStack(spacing: 0) {
                                ForEach(group.entries) { entry in
                                    CardEntryRow(entry: entry) { route = .edit(entry) }
                                        .padding(.horizontal, Theme.Spacing.md)
                                }
                            }
                            .cardSurface(radius: Theme.Radius.control)
                        }
                    }
                }
            }
            .padding(Theme.Spacing.gutter)
            .animation(Motion.step, value: kind)
        }
        .background(Theme.background)
        .navigationTitle("Health")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Add", systemImage: "plus") { route = .new(kind, profileID) }
                    .disabled(model.isReadOnly)
            }
        }
        .sheet(item: $route) { LogSheet(draft: $0.draft) }
    }
}
