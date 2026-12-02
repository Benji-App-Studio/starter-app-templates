import SwiftUI

/// Any past day in full: its own rings and every logged food, editable like today.
struct DayDetailView: View {
    let day: Int

    var body: some View {
        DayLabel(day: day, isToday: false)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Theme.paper, for: .navigationBar)
    }
}
