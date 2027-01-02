import Foundation

enum AppTab: String, CaseIterable, Identifiable {
    case table, shelf, kitchen, me

    var id: String { rawValue }
    /// Its place in the bar, from the left.
    var place: Int { Self.allCases.firstIndex(of: self) ?? 0 }
    var title: String {
        switch self {
        case .table: "Table"
        case .shelf: "Shelf"
        case .kitchen: "Kitchen"
        case .me: "Me"
        }
    }
    var symbol: String {
        switch self {
        case .table: "flame.fill"
        case .shelf: "calendar"
        case .kitchen: "fork.knife"
        case .me: "person.fill"
        }
    }
}
