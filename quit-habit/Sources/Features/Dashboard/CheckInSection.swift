import SwiftData
import SwiftUI

/// "How are you today?" until today's check-in is done, then this week's faces.
struct CheckInSection: View {
    @Environment(Router.self) private var router
    @Query(sort: \CheckIn.date, order: .reverse) private var checkIns: [CheckIn]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            if !checkedToday {
                CheckInPrompt(action: openCheckIn)
            }
            SectionTitle(title: "Daily check-in", accessory: "This week")
            WeekStrip(checkIns: checkIns)
        }
    }

    private var checkedToday: Bool {
        checkIns.contains { Calendar.current.isDateInToday($0.date) }
    }

    private func openCheckIn() {
        router.open(.checkIn)
    }
}
