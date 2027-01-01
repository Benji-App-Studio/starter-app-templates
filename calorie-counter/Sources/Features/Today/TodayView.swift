import SwiftUI

/// The day page. Holds what belongs to all days; the rows of one day come from `DayPage`.
struct TodayView: View {
    let day: Int
    /// The food search is open: the plate waits, so the bite is seen when it closes.
    let isHeld: Bool
    let onDay: (Int) -> Void
    let onAdd: (Meal) -> Void
    @Environment(AppModel.self) private var model

    var body: some View {
        GeometryReader { proxy in
            DayPage(day: day, today: model.today, plateHeight: KitchenScene.dayPlate(in: proxy.size.height), isHeld: isHeld, onDay: onDay, onAdd: onAdd)
        }
    }
}
