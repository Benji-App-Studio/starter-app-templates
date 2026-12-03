/// The chips along the top of the add-food sheet.
enum AddFoodMode: String, CaseIterable, Identifiable {
    case search = "Search"
    case quickAdd = "Quick Add"
    case recent = "My foods"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .search: "magnifyingglass"
        case .quickAdd: "bolt"
        case .recent: "clock"
        }
    }
}
