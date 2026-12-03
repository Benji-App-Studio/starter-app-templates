import Foundation

/// The "All ⌄" pill on Home: which habits the list shows.
enum HomeFilter: String, CaseIterable, Identifiable {
    case all, unmet, now, morning, afternoon, evening

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: "All"
        case .unmet: "Unmet"
        case .now: "Now"
        case .morning: "Morning"
        case .afternoon: "Afternoon"
        case .evening: "Evening"
        }
    }

    func includes(_ habit: Habit, on date: Date) -> Bool {
        switch self {
        case .all: true
        case .unmet: !habit.isMet(on: date) && !habit.isSkipped(on: date)
        case .now: habit.time == .anytime || habit.time == TimeOfDay.current()
        case .morning: habit.time == .morning || habit.time == .anytime
        case .afternoon: habit.time == .afternoon || habit.time == .anytime
        case .evening: habit.time == .evening || habit.time == .anytime
        }
    }
}
