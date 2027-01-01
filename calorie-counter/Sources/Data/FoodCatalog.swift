import Foundation

/// The built-in foods from `FoodList`, and the search through them.
nonisolated enum FoodCatalog {
    static let foods: [Food] = FoodList.text.split(separator: "\n").compactMap { food(line: $0) }
    private static let byID = Dictionary(foods.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
    private static let byName = Dictionary(foods.map { ($0.name, $0) }, uniquingKeysWith: { first, _ in first })

    static func food(id: String) -> Food? { byID[id] }
    static func food(named name: String) -> Food? { byName[name] }

    /// Foods where every typed word starts a word of the name, the closest names first. What the person
    /// doesn't eat comes last instead of being hidden: plans change, and so do kitchens.
    static func search(_ query: String, avoiding: Set<FoodTag> = []) -> [Food] {
        let words = Self.words(query)
        guard !words.isEmpty else { return foods.sorted { rank($0, avoiding) < rank($1, avoiding) } }
        return foods
            .filter { food in
                let parts = Self.words(food.name)
                return words.allSatisfy { word in parts.contains { $0.hasPrefix(word) } }
            }
            .sorted { left, right in
                (rank(left, avoiding), closeness(left, words), left.name.count) < (rank(right, avoiding), closeness(right, words), right.name.count)
            }
    }

    /// 0 when the words are the food itself ("egg" and "Egg, boiled or fried"), 1 when the name starts with
    /// them ("Egg white"), 2 for the rest.
    private static func closeness(_ food: Food, _ typed: [String]) -> Int {
        let itself = Self.words(String(food.name.prefix { $0 != "," }))
        return itself == typed ? 0 : itself.first?.hasPrefix(typed[0]) == true ? 1 : 2
    }

    private static func rank(_ food: Food, _ avoiding: Set<FoodTag>) -> Int { food.tags.isDisjoint(with: avoiding) ? 0 : 1 }

    private static func words(_ text: String) -> [String] {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
            .split { !$0.isLetter && !$0.isNumber && $0 != "%" }
            .map(String.init)
    }

    private static func food(line: Substring) -> Food? {
        let parts = line.split(separator: "|", omittingEmptySubsequences: false).map { $0.trimmingCharacters(in: .whitespaces) }
        guard parts.count == 12 else { return nil }
        let numbers = parts[3...10].compactMap(Double.init)
        guard numbers.count == 8 else { return nil }
        return Food(
            id: parts[0], name: parts[1], serving: parts[2], calories: Int(numbers[0]),
            protein: numbers[1], carbs: numbers[2], fat: numbers[3],
            nutrients: Nutrients(fiber: numbers[4], sugars: numbers[5], saturatedFat: numbers[6], sodium: numbers[7]),
            tags: Set(parts[11].split(separator: " ").compactMap { FoodTag(rawValue: String($0)) })
        )
    }
}
