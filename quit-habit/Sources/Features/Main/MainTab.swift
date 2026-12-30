import Foundation

/// The four destinations around the + button.
enum MainTab: String, CaseIterable, Identifiable {
    case progress, diary, circle, explore

    var id: String { rawValue }
    /// Its place in the bar, which decides from which side it slides in.
    var index: Int { Self.allCases.firstIndex(of: self) ?? 0 }

    var title: String {
        switch self {
        case .progress: "Progress"
        case .diary: "Diary"
        case .circle: "Circle"
        case .explore: "Explore"
        }
    }

    var symbol: String {
        switch self {
        case .progress: "chart.line.uptrend.xyaxis"
        case .diary: "book.closed"
        case .circle: "person.2"
        case .explore: "safari"
        }
    }
}
