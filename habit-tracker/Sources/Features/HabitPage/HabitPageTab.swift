import Foundation

/// The footer switch on the habit page.
enum HabitPageTab: String, CaseIterable, Identifiable {
    case memo, stat

    var id: String { rawValue }
    var title: String { self == .memo ? "Memo" : "Stat" }
}
