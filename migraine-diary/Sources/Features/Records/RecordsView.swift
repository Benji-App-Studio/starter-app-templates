import SwiftData
import SwiftUI

/// Every record, as a month calendar coloured by pain or as a list. The share button makes the
/// doctor report.
struct RecordsView: View {
    enum Mode: String, CaseIterable, Identifiable {
        case calendar, list
        var id: String { rawValue }
        var title: String { self == .calendar ? "Calendar" : "Attacks" }
    }

    @Environment(AppModel.self) private var model
    @Query(sort: \Attack.start, order: .reverse) private var attacks: [Attack]
    @State private var mode: Mode = .calendar
    @State private var exporting = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    Picker("View", selection: $mode) {
                        ForEach(Mode.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    if attacks.isEmpty {
                        EmptyState(art: "art-journal", title: "No records yet",
                                   message: "Tap the bolt below whenever a headache starts. It takes a few seconds.",
                                   actionTitle: "Log an attack") { model.startLog() }
                            .padding(.top, Theme.Spacing.lg)
                    } else if mode == .calendar {
                        CalendarPane(attacks: attacks)
                            .transition(.opacity)
                    } else {
                        AttackListPane(attacks: attacks)
                            .transition(.opacity)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Size.tabBar + Theme.Spacing.xl)
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("Records")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Report for your doctor", systemImage: "square.and.arrow.up") { exporting = true }
                }
            }
            .sheet(isPresented: $exporting) {
                ExportSheet()
            }
            .motion(Motion.screen, value: mode)
            .sensoryFeedback(.selection, trigger: mode)
        }
    }
}
