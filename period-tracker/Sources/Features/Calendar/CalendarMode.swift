import Foundation

enum CalendarMode: String, CaseIterable, Identifiable {
    case month, year

    var id: String { rawValue }
    var title: String { self == .month ? "Month" : "Year" }
}
