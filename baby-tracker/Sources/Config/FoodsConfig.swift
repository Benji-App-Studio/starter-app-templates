import Foundation

/// The starter list of first foods in the Solids picker. Parents can add their own by name.
enum FoodsConfig {
    static let all: [Food] = [
        Food(name: "Apple", category: "Fruit", icon: "food-apple"),
        Food(name: "Applesauce", category: "Fruit", icon: "food-applesauce"),
        Food(name: "Avocado", category: "Fruit", icon: "food-avocado"),
        Food(name: "Banana", category: "Fruit", icon: "food-banana"),
        Food(name: "Blueberries", category: "Fruit", icon: "food-blueberries"),
        Food(name: "Bread", category: "Grain", icon: "food-bread"),
        Food(name: "Broccoli", category: "Vegetable", icon: "food-broccoli"),
        Food(name: "Butternut Squash", category: "Vegetable", icon: "food-squash"),
        Food(name: "Carrot", category: "Vegetable", icon: "food-carrot"),
        Food(name: "Potato", category: "Vegetable", icon: "food-potato"),
        Food(name: "Oatmeal", category: "Grain", icon: "food-oatmeal"),
        Food(name: "Yogurt", category: "Dairy", icon: "food-yogurt"),
        Food(name: "Egg", category: "Protein", icon: "food-egg"),
        Food(name: "Rice", category: "Grain", icon: "food-rice"),
    ]

    static func icon(for name: String) -> String {
        all.first { $0.name == name }?.icon ?? "icon-solids"
    }
}
