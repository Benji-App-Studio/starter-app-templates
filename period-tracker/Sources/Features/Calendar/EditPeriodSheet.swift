import SwiftData
import SwiftUI

/// "Edit period": the last twelve months as tappable circles. Save rewrites the period days.
struct EditPeriodSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(filter: #Predicate<DayLog> { $0.isPeriod }) private var periodLogs: [DayLog]
    @State private var days: Set<Date> = []
    @State private var loaded = false
    @State private var saved = false

    var body: some View {
        NavigationStack {
            PeriodMonthsScroller(months: 12, days: $days, periodLength: model.periodLength)
                .padding(.top, Theme.Spacing.sm)
                .background(Theme.background)
                .navigationTitle("Edit period")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { dismiss() }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            DayLogs.setPeriodDays(days, in: context)
                            saved = true
                            dismiss()
                        }
                        .fontWeight(.semibold)
                    }
                }
        }
        .onAppear {
            guard !loaded else { return }
            days = Set(periodLogs.map(\.day))
            loaded = true
        }
        .sensoryFeedback(.success, trigger: saved)
    }
}
