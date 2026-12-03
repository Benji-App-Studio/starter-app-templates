import Foundation

/// The categories a fresh install starts with. People rename, recolour and add their own.
enum DefaultCategories {
    struct Seed {
        let name: String
        let symbol: String
        let color: Int
        let kind: CategoryKind
    }

    static let all: [Seed] = [
        Seed(name: "Groceries", symbol: "cart", color: 1, kind: .expense),
        Seed(name: "Rent", symbol: "house", color: 0, kind: .expense),
        Seed(name: "Restaurant", symbol: "fork.knife", color: 6, kind: .expense),
        Seed(name: "Coffee", symbol: "cup.and.saucer", color: 7, kind: .expense),
        Seed(name: "Travel", symbol: "airplane", color: 5, kind: .expense),
        Seed(name: "Fuel", symbol: "fuelpump", color: 2, kind: .expense),
        Seed(name: "Taxi", symbol: "car", color: 1, kind: .expense),
        Seed(name: "Gym", symbol: "dumbbell", color: 3, kind: .expense),
        Seed(name: "Internet", symbol: "wifi", color: 0, kind: .expense),
        Seed(name: "Entertainment", symbol: "popcorn", color: 6, kind: .expense),
        Seed(name: "Shopping", symbol: "bag", color: 4, kind: .expense),
        Seed(name: "Health", symbol: "cross.case", color: 3, kind: .expense),
        Seed(name: "Gift", symbol: "gift", color: 2, kind: .expense),
        Seed(name: "Vacation", symbol: "beach.umbrella", color: 5, kind: .expense),
        Seed(name: "Salary", symbol: "dollarsign", color: 3, kind: .income),
        Seed(name: "Freelance", symbol: "laptopcomputer", color: 4, kind: .income),
        Seed(name: "Investments", symbol: "percent", color: 0, kind: .income),
        Seed(name: "Gifts received", symbol: "gift", color: 2, kind: .income),
    ]
}
