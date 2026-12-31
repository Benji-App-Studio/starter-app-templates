import SwiftData
import SwiftUI

/// Medical and vaccine entries by day, with a switch between the two and Add.
struct HealthListView: View {
    @State var kind: LogKind
    let profileID: UUID
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Query private var entries: [LogEntry]

    init(kind: LogKind, profileID: UUID) {
        _kind = State(initialValue: kind)
        self.profileID = profileID
        let raws = [LogKind.medical, .vaccine].map(\.rawValue)
        _entries = Query(filter: #Predicate { $0.profileID == profileID && raws.contains($0.kindRaw) }, sort: \.start, order: .reverse)
    }

    var body: some View {
        let days = Dictionary(grouping: entries.filter { $0.kind == kind }) { Calendar.current.startOfDay(for: $0.start) }
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                SegmentedPicker(options: [(LogKind.medical, "Medical"), (.vaccine, "Vaccines")], selection: $kind)
                if days.isEmpty {
                    EmptyNote(icon: kind.icon, title: kind == .vaccine ? "No vaccines yet" : "Nothing medical yet",
                              message: kind == .vaccine ? "Keep the vaccines of each visit in one place." : "Temperatures and medicine doses go here.")
                }
                ForEach(days.keys.sorted(by: >), id: \.self) { day in
                    ListSection(title: Format.day(day)) {
                        ForEach(days[day] ?? []) { entry in
                            TimelineRow(entry: entry) { navigator.edit(entry) }
                        }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
            .animation(Motion.card, value: kind)
        }
        .background(Theme.background)
        .navigationTitle("Health")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Add", systemImage: "plus") { navigator.log(kind, for: profileID, model: model) }
            }
        }
    }
}
