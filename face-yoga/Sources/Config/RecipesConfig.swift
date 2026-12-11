import Foundation

/// Bundled recipes. The first is free; the rest open with PRO.
enum RecipesConfig {
    static let all: [Recipe] = [
        Recipe(id: "berry-oats", title: "Creamy Berry and Pecan Oats", art: Art.Recipe.oats, kilocalories: 290,
               tags: ["High Fibre", "Vegetarian", "Low Sodium"], carbs: 62, protein: 14, fat: 24,
               ingredients: [
                   .init(name: "Rolled oats", amount: "½ cup"),
                   .init(name: "Water or milk", amount: "1 cup"),
                   .init(name: "Pinch of salt", amount: "1"),
                   .init(name: "Blueberries, fresh or frozen", amount: "½ cup"),
                   .init(name: "Plain yoghurt", amount: "2 tablespoons"),
                   .init(name: "Chopped pecans", amount: "1 tablespoon"),
                   .init(name: "Honey or maple syrup", amount: "1 teaspoon"),
               ],
               instructions: "Bring the water and salt to a boil in a small pan. Stir in the oats, lower the heat and cook for about five minutes, stirring now and then, until creamy. Take off the heat, cover and rest for two minutes. Top with the blueberries, yoghurt, pecans and a little honey."),
        Recipe(id: "green-smoothie", title: "Green Glow Smoothie", art: Art.Recipe.smoothie, kilocalories: 240,
               tags: ["Vegan", "No Cooking", "Gluten Free"], carbs: 48, protein: 10, fat: 42,
               ingredients: [
                   .init(name: "Spinach leaves", amount: "1 large handful"),
                   .init(name: "Ripe avocado", amount: "½"),
                   .init(name: "Banana", amount: "1 small"),
                   .init(name: "Unsweetened plant milk", amount: "1 cup"),
                   .init(name: "Lime juice", amount: "1 teaspoon"),
                   .init(name: "Ice", amount: "a few cubes"),
               ],
               instructions: "Put everything in a blender, leaves first. Blend for a minute until completely smooth. Add a splash more milk if it is too thick, pour into a glass and drink straight away.",
               isPro: true),
        Recipe(id: "salmon-citrus", title: "Salmon and Citrus Salad", art: Art.Recipe.salad, kilocalories: 430,
               tags: ["High Protein", "Gluten Free", "Omega-3"], carbs: 18, protein: 34, fat: 48,
               ingredients: [
                   .init(name: "Salmon fillet", amount: "1 (about 130 g)"),
                   .init(name: "Mixed leaves", amount: "2 handfuls"),
                   .init(name: "Orange, in segments", amount: "1"),
                   .init(name: "Avocado, sliced", amount: "½"),
                   .init(name: "Olive oil", amount: "1 tablespoon"),
                   .init(name: "Lemon juice", amount: "1 tablespoon"),
                   .init(name: "Salt and pepper", amount: "to taste"),
               ],
               instructions: "Season the salmon and cook it skin side down in a hot pan for four minutes, then turn and cook two minutes more. Whisk the oil and lemon juice with a pinch of salt. Toss the leaves in half the dressing, lay the orange, avocado and flaked salmon on top, and spoon over the rest.",
               isPro: true),
    ]
}
