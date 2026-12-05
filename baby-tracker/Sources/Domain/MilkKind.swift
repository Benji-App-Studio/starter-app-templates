import Foundation

enum MilkKind: String, Choice {
    case breastMilk, formula
    var title: String { self == .breastMilk ? "Breast milk" : "Formula" }
    var icon: String { self == .breastMilk ? "milk-breast" : "milk-formula" }
}
