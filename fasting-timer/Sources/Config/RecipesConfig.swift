import Foundation

/// The recipes, one for each plate. The first two are free, the others are part of Pro. Add a recipe with its own `plate-*`
/// picture, so that the picture is always the meal.
enum RecipesConfig {
    static let recipes: [Recipe] = [
        Recipe(id: "grain-bowl", title: "Salmon grain bowl", image: "plate-bowl", minutes: 25, kilocalories: 520,
               carbs: 48, protein: 34, fat: 20, slot: .lunch,
               ingredients: ["120 g salmon fillet", "60 g quinoa", "½ avocado", "1 handful spinach", "1 tbsp soy sauce", "Sesame seeds"],
               steps: ["Cook the quinoa as the packet says.", "Pan-fry the salmon 4 minutes a side.", "Fill a bowl with spinach, quinoa and sliced avocado.", "Top with the salmon, soy sauce and sesame."],
               isFree: true),
        Recipe(id: "green-salad", title: "Crunchy green salad", image: "plate-salad", minutes: 10, kilocalories: 310,
               carbs: 18, protein: 12, fat: 21, slot: .lunch,
               ingredients: ["2 handfuls mixed leaves", "½ cucumber", "40 g feta", "1 tbsp olive oil", "Lemon juice", "A few walnuts"],
               steps: ["Slice the cucumber.", "Toss leaves, cucumber and walnuts.", "Crumble the feta over it.", "Dress with oil and lemon."],
               isFree: true),
        Recipe(id: "roast-chicken", title: "Lemon herb chicken", image: "plate-chicken", minutes: 40, kilocalories: 610,
               carbs: 35, protein: 52, fat: 26, slot: .dinner,
               ingredients: ["2 chicken thighs", "200 g baby potatoes", "1 lemon", "2 garlic cloves", "Rosemary", "1 tbsp olive oil"],
               steps: ["Heat the oven to 200 °C.", "Halve the potatoes and toss with oil, garlic and rosemary.", "Add the chicken and lemon slices.", "Roast 35 minutes until golden."],
               isFree: false),
        Recipe(id: "lean-burger", title: "Lean turkey burger", image: "plate-burger", minutes: 20, kilocalories: 560,
               carbs: 42, protein: 38, fat: 24, slot: .dinner,
               ingredients: ["120 g turkey mince", "1 wholegrain bun", "Lettuce and tomato", "1 tbsp yoghurt sauce", "Pinch of paprika"],
               steps: ["Season the mince with paprika and shape a patty.", "Grill 5 minutes a side.", "Toast the bun.", "Build with lettuce, tomato and sauce."],
               isFree: false),
    ]
}
