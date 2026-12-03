import Foundation

/// A sample recipe for the program page and the Coach tab. Photos are generated for BiteCount.
struct Recipe: Identifiable, Hashable {
    let id: String
    let name: String
    let image: String
    let calories: Int
    let minutes: Int

    static let samples = [
        Recipe(id: "smoothie", name: "Mango mint green smoothie", image: "recipe-smoothie", calories: 150, minutes: 10),
        Recipe(id: "wok", name: "Sweet and sour veggie noodles", image: "recipe-wok", calories: 270, minutes: 35),
        Recipe(id: "tofu", name: "Spicy tofu rice bowl", image: "recipe-tofu", calories: 480, minutes: 40),
    ]
}
