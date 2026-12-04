import Foundation

/// Sample recipes. The first two are free; the rest open with PRO. Edit freely.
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
               steps: ["Slice the cucumber.", "Toss leaves, cucumber and walnuts.", "Crumble over the feta.", "Dress with oil and lemon."],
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
        Recipe(id: "overnight-oats", title: "Berry overnight oats", image: "plate-bowl", minutes: 5, kilocalories: 380,
               carbs: 56, protein: 16, fat: 10, slot: .breakfast,
               ingredients: ["50 g oats", "150 ml milk", "100 g Greek yoghurt", "A handful of berries", "1 tsp honey"],
               steps: ["Stir oats, milk and yoghurt in a jar.", "Chill overnight.", "Top with berries and honey."],
               isFree: false),
        Recipe(id: "veggie-plate", title: "Hummus veggie plate", image: "plate-salad", minutes: 10, kilocalories: 240,
               carbs: 22, protein: 9, fat: 13, slot: .snacks,
               ingredients: ["60 g hummus", "1 carrot", "½ pepper", "Cucumber sticks", "4 crackers"],
               steps: ["Cut the vegetables into sticks.", "Spoon the hummus into a small bowl.", "Serve with the crackers."],
               isFree: false),
    ]
}
