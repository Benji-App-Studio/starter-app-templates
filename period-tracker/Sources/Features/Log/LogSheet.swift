import SwiftData
import SwiftUI

/// The day editor, opened by the centre +, "Add symptom" and the calendar. A strip of the week on
/// top switches day; everything below writes straight to that day's log. Logs left empty are removed
/// when you switch day or close.
struct LogSheet: View {
    @State var day: Date
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var log: DayLog?
    @State private var showsEditPeriod = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    WeekStrip(selected: $day)
                    if let log {
                        LogForm(log: log, onEditPeriod: { showsEditPeriod = true })
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Theme.background)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
            .sheet(isPresented: $showsEditPeriod) {
                EditPeriodSheet()
            }
        }
        .onAppear { load(day) }
        .onChange(of: day) { old, new in
            tidy()
            load(new)
        }
        .onDisappear { tidy() }
    }

    private var title: String {
        DayKey.isSameDay(day, .now) ? "Today" : day.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())
    }

    private func load(_ day: Date) {
        log = DayLogs.log(for: day, in: context)
    }

    /// Saves, and drops the log if nothing ended up on it.
    private func tidy() {
        if let log, log.isEmpty {
            context.delete(log)
        }
        try? context.save()
    }
}
