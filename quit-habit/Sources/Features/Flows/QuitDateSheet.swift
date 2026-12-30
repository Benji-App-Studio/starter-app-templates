import SwiftData
import SwiftUI

/// Set or change the quit date. Up to a year ahead; earlier dates count up straight away.
struct QuitDateSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router
    @Environment(\.modelContext) private var context
    @State private var date = Date.now
    @State private var saved = 0

    var body: some View {
        FlowPage(title: "My quit date", leading: .close, onLeading: router.close, buttonTitle: "Save", onContinue: save) {
            Text("Pick the moment your counter starts. You can change it later.")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.secondary)
            DatePicker("Quit date", selection: $date, in: range)
                .datePickerStyle(.graphical)
                .tint(Theme.accent)
                .card(padding: Theme.Spacing.sm)
        }
        .onAppear { date = model.profile.quitDate ?? .now }
        .sensoryFeedback(.success, trigger: saved)
    }

    private var range: ClosedRange<Date> {
        let calendar = Calendar.current
        return (calendar.date(byAdding: .year, value: -10, to: .now) ?? .now)...(calendar.date(byAdding: .year, value: 1, to: .now) ?? .now)
    }

    private func save() {
        model.profile.quitDate = date
        // What an earlier date brings with it was reached before today: points, but no celebration.
        model.markGoalsSeen(in: context)
        saved += 1
        router.close()
    }
}
