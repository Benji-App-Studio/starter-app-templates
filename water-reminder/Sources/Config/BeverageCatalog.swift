import Foundation

/// The drinks a new install starts with. Edit freely: ids must stay unique and never change once
/// shipped, because logged drinks remember them.
enum BeverageCatalog {
    static let waterID = "water"

    static let seeds: [BeverageSeed] = [
        BeverageSeed(id: waterID, name: "Water", sizeMl: 250, hydration: 100, cup: .glass, color: 0x2F9BF0, enabled: true, free: true),
        BeverageSeed(id: "green-tea", name: "Green tea", sizeMl: 250, hydration: 90, caffeineMg: 25, cup: .mug, color: 0x5DBB46, enabled: true, free: true),
        BeverageSeed(id: "coffee", name: "Coffee", sizeMl: 200, hydration: 60, caffeineMg: 95, cup: .takeaway, color: 0x7B4A2E, enabled: true, free: true),
        BeverageSeed(id: "juice", name: "Juice", sizeMl: 250, hydration: 80, sugary: true, cup: .bottle, color: 0xF5A623, enabled: true, free: true),
        BeverageSeed(id: "smoothie", name: "Smoothie", sizeMl: 300, hydration: 70, sugary: true, cup: .takeaway, color: 0xEC6F9A, enabled: true),
        BeverageSeed(id: "milk", name: "Milk", sizeMl: 250, hydration: 90, cup: .tall, color: 0xB9C6DA, enabled: true),
        BeverageSeed(id: "sparkling-water", name: "Sparkling water", sizeMl: 330, hydration: 100, cup: .tall, color: 0x6EC3F2),
        BeverageSeed(id: "lemon-water", name: "Lemon water", sizeMl: 300, hydration: 100, cup: .glass, color: 0xE8CC3A),
        BeverageSeed(id: "coconut-water", name: "Coconut water", sizeMl: 330, hydration: 90, cup: .bottle, color: 0xC7A97A),
        BeverageSeed(id: "black-tea", name: "Black tea", sizeMl: 250, hydration: 90, caffeineMg: 47, cup: .teacup, color: 0xA0522D),
        BeverageSeed(id: "herbal-tea", name: "Herbal tea", sizeMl: 250, hydration: 100, cup: .teacup, color: 0xA7BE3C),
        BeverageSeed(id: "decaf", name: "Decaf coffee", sizeMl: 200, hydration: 80, caffeineMg: 3, cup: .takeaway, color: 0xA67B5B),
        BeverageSeed(id: "latte", name: "Latte", sizeMl: 300, hydration: 70, caffeineMg: 75, cup: .tall, color: 0xC89F78),
        BeverageSeed(id: "soda", name: "Soda", sizeMl: 330, hydration: 80, caffeineMg: 34, sugary: true, cup: .can, color: 0xE0483C),
        BeverageSeed(id: "lemonade", name: "Lemonade", sizeMl: 300, hydration: 80, sugary: true, cup: .glass, color: 0xF2B632),
        BeverageSeed(id: "energy-drink", name: "Energy drink", sizeMl: 250, hydration: 60, caffeineMg: 80, sugary: true, cup: .can, color: 0x2FB5BE),
        BeverageSeed(id: "sports-drink", name: "Sports drink", sizeMl: 500, hydration: 95, sugary: true, cup: .bottle, color: 0x4C7DFF),
        BeverageSeed(id: "protein-shake", name: "Protein shake", sizeMl: 300, hydration: 70, cup: .bottle, color: 0x9B7BD4),
        BeverageSeed(id: "beer", name: "Beer", sizeMl: 330, hydration: 50, alcohol: true, cup: .tall, color: 0xE3A13A),
        BeverageSeed(id: "wine", name: "Wine", sizeMl: 150, hydration: 30, alcohol: true, cup: .stemmed, color: 0x9E2045),
    ]

    /// Colours offered when creating or editing a drink.
    static let palette: [UInt32] = [
        0x2F9BF0, 0x6EC3F2, 0x2FB5BE, 0x5DBB46, 0xA7BE3C, 0xE8CC3A, 0xF5A623,
        0xE0483C, 0xEC6F9A, 0x9B7BD4, 0x7B4A2E, 0xC89F78, 0xB9C6DA,
    ]
    static let hydrationChoices = Array(stride(from: 0, through: 100, by: 5))
    static let caffeineChoices = [0, 3, 10, 25, 34, 47, 60, 75, 80, 95, 120, 150, 200]
}
