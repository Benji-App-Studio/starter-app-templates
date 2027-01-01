import Foundation

/// A plate for one person, made of foods from the list, so its calories, macros and "contains" always add up.
struct Recipe: Identifiable, Hashable {
    struct Part: Hashable {
        /// The id in `FoodList` and how many of its servings go in.
        let foodID: String
        let servings: Double
        /// What the person reads: "170 g Greek yogurt".
        let text: String
    }

    let id: String
    let name: String
    let image: String
    let minutes: Int
    var isPremium = true
    let parts: [Part]
    let steps: [String]

    /// The whole plate as one food, ready to log.
    var food: Food {
        var total = (calories: 0.0, protein: 0.0, carbs: 0.0, fat: 0.0)
        var nutrients = Nutrients()
        var tags: Set<FoodTag> = []
        for part in parts {
            guard let food = FoodCatalog.food(id: part.foodID) else { continue }
            total.calories += Double(food.calories) * part.servings
            total.protein += food.protein * part.servings
            total.carbs += food.carbs * part.servings
            total.fat += food.fat * part.servings
            if let known = food.nutrients { nutrients = nutrients + known * part.servings }
            tags.formUnion(food.tags)
        }
        return Food(id: "recipe-\(id)", name: name, serving: "1 plate", calories: Int(total.calories.rounded()),
                    protein: total.protein, carbs: total.carbs, fat: total.fat, nutrients: nutrients, tags: tags)
    }

    static let all = [
        Recipe(id: "yogurt-bowl", name: "Berry yogurt bowl", image: "meal-breakfast", minutes: 5, isPremium: false, parts: [
            Part(foodID: "greek-yogurt", servings: 1, text: "170 g Greek yogurt"),
            Part(foodID: "granola", servings: 0.5, text: "1/4 cup granola"),
            Part(foodID: "berries", servings: 0.5, text: "1/2 cup mixed berries"),
            Part(foodID: "honey", servings: 0.5, text: "1/2 tbsp honey"),
        ], steps: ["Put the yogurt in a bowl.", "Add the berries and the granola.", "Finish with the honey. Eat it at once, so the granola stays crisp."]),
        Recipe(id: "chickpea-salad", name: "Chickpea and avocado salad", image: "meal-lunch", minutes: 10, isPremium: false, parts: [
            Part(foodID: "salad", servings: 1, text: "2 cups green salad"),
            Part(foodID: "chickpeas", servings: 0.75, text: "3/4 cup cooked chickpeas"),
            Part(foodID: "avocado", servings: 1, text: "1/2 avocado"),
            Part(foodID: "tomato", servings: 1, text: "1 tomato"),
            Part(foodID: "olive-oil", servings: 0.5, text: "1/2 tbsp olive oil, and lemon juice"),
        ], steps: ["Rinse the chickpeas and let them dry.", "Cut the tomato and the avocado.", "Mix all with the salad, the oil, lemon juice and a little salt."]),
        Recipe(id: "salmon-plate", name: "Salmon with rice and broccoli", image: "meal-dinner", minutes: 25, isPremium: false, parts: [
            Part(foodID: "salmon", servings: 1.3, text: "130 g salmon"),
            Part(foodID: "rice", servings: 0.75, text: "3/4 cup cooked rice"),
            Part(foodID: "broccoli", servings: 1.5, text: "1 1/2 cups broccoli"),
            Part(foodID: "olive-oil", servings: 0.5, text: "1/2 tbsp olive oil"),
        ], steps: ["Cook the rice.", "Rub the salmon with the oil and salt. Bake it for 12 to 15 minutes at 200 °C (400 °F).", "Steam the broccoli for 5 minutes. It should still be firm.", "Put all on one plate, with a slice of lemon."]),
        Recipe(id: "carrot-rice", name: "Roasted carrots with herb rice", image: "spot-carrot-rice", minutes: 30, parts: [
            Part(foodID: "carrots", servings: 1.5, text: "1 1/2 cups carrots"),
            Part(foodID: "rice", servings: 1, text: "1 cup cooked rice"),
            Part(foodID: "hummus", servings: 2, text: "4 tbsp hummus"),
            Part(foodID: "olive-oil", servings: 1, text: "1 tbsp olive oil"),
        ], steps: ["Cut the carrots in sticks and mix them with the oil and salt.", "Roast them for 25 minutes at 200 °C (400 °F).", "Stir parsley into the warm rice.", "Serve the carrots on the rice, with the hummus beside it."]),
        Recipe(id: "corn-salad", name: "Tomato and sweetcorn salad", image: "spot-water-salad", minutes: 10, parts: [
            Part(foodID: "salad", servings: 1, text: "2 cups green salad"),
            Part(foodID: "tomato", servings: 2, text: "2 tomatoes"),
            Part(foodID: "sweetcorn", servings: 1, text: "1 cup sweetcorn"),
            Part(foodID: "feta", servings: 1.5, text: "45 g feta"),
            Part(foodID: "vinaigrette", servings: 0.5, text: "1 tbsp vinaigrette"),
        ], steps: ["Cut the tomatoes in pieces.", "Mix them with the salad and the sweetcorn.", "Break the feta over it and add the vinaigrette."]),
        Recipe(id: "green-egg-plate", name: "Egg and green snack plate", image: "spot-fruit-mix", minutes: 12, parts: [
            Part(foodID: "egg", servings: 2, text: "2 eggs"),
            Part(foodID: "broccoli", servings: 1, text: "1 cup broccoli"),
            Part(foodID: "kiwi", servings: 1, text: "1 kiwi"),
            Part(foodID: "strawberries", servings: 1, text: "1 cup strawberries"),
        ], steps: ["Boil the eggs for 8 minutes, then cool them in cold water.", "Steam the broccoli for 4 minutes.", "Cut all in halves and put it on one plate. It is good cold too, for work."]),
        Recipe(id: "chicken-burger", name: "Chicken burger at home", image: "food-burger", minutes: 20, parts: [
            Part(foodID: "burger-bun", servings: 1, text: "1 burger bun"),
            Part(foodID: "chicken-breast", servings: 1.2, text: "120 g chicken breast"),
            Part(foodID: "cheese", servings: 0.67, text: "1 slice of cheddar (20 g)"),
            Part(foodID: "salad", servings: 0.5, text: "1 cup green salad"),
            Part(foodID: "tomato", servings: 0.5, text: "1/2 tomato"),
            Part(foodID: "ketchup", servings: 1, text: "1 tbsp ketchup"),
            Part(foodID: "olive-oil", servings: 0.5, text: "1/2 tbsp olive oil"),
        ], steps: ["Press the chicken flat and season it.", "Fry it in the oil for 4 to 5 minutes on each side, until it is white inside. Put the cheese on it for the last minute.", "Toast the bun.", "Build the burger with the salad, the tomato and the ketchup."]),
        Recipe(id: "banana-bites", name: "Banana bites with peanut butter", image: "food-banana", minutes: 5, parts: [
            Part(foodID: "banana", servings: 1, text: "1 banana"),
            Part(foodID: "peanut-butter", servings: 1, text: "1 tbsp peanut butter"),
            Part(foodID: "chocolate", servings: 0.5, text: "1 square of dark chocolate"),
        ], steps: ["Cut the banana in thick slices.", "Put a little peanut butter on each slice.", "Grate the chocolate over them. Ten minutes in the freezer makes them even better."]),
    ]

    /// Without what the person doesn't eat; the free ones first.
    static func fitting(_ avoids: Set<FoodTag>) -> [Recipe] {
        let fits = all.filter { $0.food.tags.isDisjoint(with: avoids) }
        return fits.filter { !$0.isPremium } + fits.filter(\.isPremium)
    }
}
