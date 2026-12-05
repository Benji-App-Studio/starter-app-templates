import Foundation

enum BabySex: String, Choice {
    case boy, girl, none
    var title: String { rawValue.capitalized }
    var icon: String { "person" }
}
