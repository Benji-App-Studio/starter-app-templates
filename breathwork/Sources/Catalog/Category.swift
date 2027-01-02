/// What kind of breath it is. Each kind has its own paper on the bellows, its own chord and its own row
/// in the book.
enum Category: String, CaseIterable, Identifiable, Sendable {
    case calm, sleep, energize, focus, relief, balance

    var id: String { rawValue }

    var title: String {
        switch self {
        case .calm: "Calm"
        case .sleep: "Sleep"
        case .energize: "Energy"
        case .focus: "Focus"
        case .relief: "Relief"
        case .balance: "Balance"
        }
    }

    var paper: BellowsPaper {
        switch self {
        case .calm: .waves
        case .sleep: .stars
        case .energize: .rays
        case .focus: .diamonds
        case .relief: .leaves
        case .balance: .halves
        }
    }

    /// The rows of the book from top to bottom, high notes first.
    static let bookRows: [Category] = [.energize, .focus, .balance, .relief, .calm, .sleep]
}
