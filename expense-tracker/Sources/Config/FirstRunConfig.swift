import Foundation

/// The numbers and choices of the first run. Edit them here.
enum FirstRunConfig {
    /// Envelopes that are chosen when the page opens, by the name of a starter category.
    static let chosen = ["Groceries", "Restaurant", "Coffee", "Shopping", "Entertainment"]

    /// How a first budget is split: the weight of each starter category. Others weigh `otherWeight`.
    static let weights: [String: Double] = [
        "Rent": 40, "Groceries": 20, "Restaurant": 8, "Coffee": 3, "Travel": 8, "Fuel": 7, "Taxi": 3,
        "Gym": 3, "Internet": 3, "Entertainment": 5, "Shopping": 8, "Health": 5, "Gift": 3, "Vacation": 8,
    ]
    static let otherWeight = 5.0

    /// Goals to save for. The one someone picks becomes a savings account with the amount they type.
    static let goals: [Goal] = [
        Goal(name: "Emergency fund", symbol: "umbrella", type: .emergencyFund),
        Goal(name: "Vacation", symbol: "airplane", type: .savings),
        Goal(name: "New car", symbol: "car", type: .savings),
        Goal(name: "New home", symbol: "house", type: .savings),
        Goal(name: "Wedding", symbol: "heart", type: .savings),
        Goal(name: "Retirement", symbol: "leaf", type: .investment),
    ]

    struct Goal: Identifiable, Hashable {
        let name: String
        let symbol: String
        let type: AccountType
        var id: String { name }
    }
}
