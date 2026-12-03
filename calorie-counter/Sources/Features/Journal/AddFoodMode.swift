/// The chips along the top of the add-food sheet.
enum AddFoodMode: String, CaseIterable, Identifiable {
    case search = "Search"
    case barcode = "Barcode"
    case photo = "Photo"
    case quickAdd = "Quick Add"
    case recent = "My foods"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .search: "magnifyingglass"
        case .barcode: "barcode.viewfinder"
        case .photo: "camera"
        case .quickAdd: "bolt"
        case .recent: "clock"
        }
    }
}
