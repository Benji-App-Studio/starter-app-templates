import Foundation

/// What a food or a recipe contains that some people don't eat. The quiz answers turn into a set of these.
nonisolated enum FoodTag: String, CaseIterable, Sendable {
    case meat, fish, dairy, egg, gluten, nuts, soy
}
