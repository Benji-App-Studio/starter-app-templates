import Foundation

enum DiaperKind: String, Choice {
    case wet, dirty, dry
    var title: String { rawValue.capitalized }
    var icon: String { "diaper-\(rawValue)" }
}
