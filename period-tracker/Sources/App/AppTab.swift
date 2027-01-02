import Foundation

enum AppTab: String, CaseIterable, Identifiable {
    case flower, calendar, herbarium, me

    var id: String { rawValue }
    /// Its place in the bar, from the left.
    var place: Int { Self.allCases.firstIndex(of: self) ?? 0 }
    var title: String {
        switch self {
        case .flower: "Flower"
        case .calendar: "Calendar"
        case .herbarium: "Herbarium"
        case .me: "Me"
        }
    }
    var symbol: String {
        switch self {
        case .flower: "camera.macro"
        case .calendar: "calendar"
        case .herbarium: "book.closed.fill"
        case .me: "person.fill"
        }
    }
}
