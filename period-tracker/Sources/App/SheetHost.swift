import SwiftUI

/// Builds the sheet that is open.
struct SheetHost: View {
    let sheet: AppSheet
    let diary: Diary

    var body: some View {
        switch sheet {
        case .day(let day): DayView(diary: diary, first: day)
        case .dates: DatesView(diary: diary)
        case .cycle(let cycle): PressedView(diary: diary, cycle: cycle)
        case .care: CareView(diary: diary)
        case .read(let article): ReadView(article: article)
        case .aboutCycle: AboutCycleView(diary: diary)
        case .reminders: RemindersView()
        case .look: LookView()
        }
    }
}
