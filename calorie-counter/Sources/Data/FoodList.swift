/// The built-in foods, one line each. Typical values for the serving named, rounded; brands and recipes differ.
///
/// id | name | serving | kcal | protein | carbs | fat | fibre | sugars | saturated fat (all g) | sodium mg | contains
///
/// `contains` lists what some people don't eat: meat, fish, dairy, egg, gluten, nuts, soy. Keep the ids of
/// foods that shipped; recipes and sample data refer to them.
nonisolated enum FoodList {
    static let text = """
    egg | Egg, boiled or fried | 1 large | 78 | 6.3 | 0.6 | 5.3 | 0 | 0.6 | 1.6 | 62 | egg
    scrambled-eggs | Scrambled eggs | 2 eggs | 200 | 13 | 2 | 15 | 0 | 2 | 5 | 290 | egg dairy
    omelette | Omelette with cheese | 2 eggs | 290 | 19 | 2 | 23 | 0 | 1 | 9 | 480 | egg dairy
    egg-white | Egg white | 1 large | 17 | 3.6 | 0.2 | 0.1 | 0 | 0.2 | 0 | 55 | egg
    oatmeal | Oatmeal, cooked | 1 cup | 160 | 6 | 27 | 3.2 | 4 | 0.6 | 0.7 | 9 | gluten
    granola | Granola | 1/2 cup | 240 | 6 | 32 | 10 | 4 | 10 | 1.5 | 60 | gluten nuts
    muesli | Muesli, no added sugar | 1/2 cup | 180 | 6 | 32 | 3 | 5 | 7 | 0.5 | 10 | gluten nuts
    cornflakes | Cornflakes | 1 cup | 100 | 2 | 24 | 0.2 | 1 | 3 | 0 | 200 | gluten
    bran-flakes | Bran flakes | 1 cup | 130 | 4 | 32 | 1 | 7 | 7 | 0.2 | 210 | gluten
    chia-pudding | Chia pudding with milk | 1 cup | 250 | 9 | 24 | 13 | 10 | 10 | 3 | 90 | dairy
    greek-yogurt | Greek yogurt, plain | 170 g pot | 100 | 17 | 6 | 0.7 | 0 | 6 | 0.2 | 61 | dairy
    yogurt-full | Yogurt, whole milk, plain | 1 cup | 150 | 8.5 | 11 | 8 | 0 | 11 | 5 | 113 | dairy
    yogurt-fruit | Fruit yogurt, low fat | 1 pot | 150 | 6 | 28 | 1.5 | 0 | 24 | 1 | 85 | dairy
    skyr | Skyr, plain | 150 g pot | 95 | 16 | 6 | 0.3 | 0 | 6 | 0.1 | 60 | dairy
    cottage-cheese | Cottage cheese, low fat | 1/2 cup | 90 | 12 | 5 | 2.5 | 0 | 4 | 1.4 | 350 | dairy
    toast | Toast, whole wheat | 1 slice | 80 | 4 | 14 | 1.1 | 2 | 1.4 | 0.2 | 145 | gluten
    white-bread | White bread | 1 slice | 75 | 2.5 | 14 | 1 | 0.7 | 1.5 | 0.2 | 140 | gluten
    sourdough | Sourdough bread | 1 slice | 130 | 5 | 25 | 1 | 1 | 1 | 0.2 | 280 | gluten
    rye-bread | Rye bread | 1 slice | 85 | 3 | 16 | 1 | 2 | 1.2 | 0.2 | 190 | gluten
    burger-bun | Burger bun | 1 bun | 150 | 5 | 27 | 2.5 | 1.2 | 4 | 0.6 | 260 | gluten
    bagel | Bagel, plain | 1 medium | 280 | 11 | 56 | 1.6 | 2.4 | 6 | 0.4 | 450 | gluten
    english-muffin | English muffin | 1 whole | 130 | 5 | 26 | 1 | 2 | 2 | 0.2 | 240 | gluten
    croissant | Croissant | 1 medium | 230 | 5 | 26 | 12 | 1.5 | 6 | 7 | 210 | gluten dairy egg
    pancakes | Pancakes, plain | 2 medium | 175 | 5 | 22 | 7 | 0.7 | 4 | 1.6 | 330 | gluten dairy egg
    waffle | Waffle | 1 round | 220 | 6 | 25 | 11 | 1 | 4 | 2.2 | 380 | gluten dairy egg
    maple-syrup | Maple syrup | 1 tbsp | 52 | 0 | 13 | 0 | 0 | 12 | 0 | 2 |
    honey | Honey | 1 tbsp | 64 | 0 | 17 | 0 | 0 | 17 | 0 | 1 |
    jam | Jam | 1 tbsp | 55 | 0 | 14 | 0 | 0.2 | 10 | 0 | 6 |
    peanut-butter | Peanut butter | 1 tbsp | 95 | 3.6 | 3.5 | 8 | 0.9 | 1.6 | 1.6 | 70 | nuts
    almond-butter | Almond butter | 1 tbsp | 98 | 3.4 | 3 | 9 | 1.6 | 0.7 | 0.7 | 36 | nuts
    hazelnut-spread | Hazelnut chocolate spread | 1 tbsp | 100 | 1 | 11.5 | 5.7 | 0.7 | 10.5 | 2 | 8 | nuts dairy soy
    butter | Butter | 1 tbsp | 100 | 0.1 | 0 | 11.5 | 0 | 0 | 7.3 | 90 | dairy
    cream-cheese | Cream cheese | 1 tbsp | 50 | 0.9 | 0.8 | 5 | 0 | 0.5 | 2.9 | 46 | dairy
    banana | Banana | 1 medium | 105 | 1.3 | 27 | 0.4 | 3.1 | 14 | 0.1 | 1 |
    apple | Apple | 1 medium | 95 | 0.5 | 25 | 0.3 | 4.4 | 19 | 0.1 | 2 |
    orange | Orange | 1 medium | 62 | 1.2 | 15 | 0.2 | 3.1 | 12 | 0 | 0 |
    mandarin | Mandarin | 1 medium | 47 | 0.7 | 12 | 0.3 | 1.6 | 9 | 0 | 2 |
    pear | Pear | 1 medium | 101 | 0.6 | 27 | 0.3 | 5.5 | 17 | 0 | 2 |
    peach | Peach | 1 medium | 59 | 1.4 | 14.3 | 0.4 | 2.3 | 12.6 | 0 | 0 |
    grapes | Grapes | 1 cup | 104 | 1.1 | 27 | 0.2 | 1.4 | 23 | 0.1 | 3 |
    berries | Mixed berries | 1 cup | 70 | 1 | 17 | 0.5 | 6 | 10 | 0 | 1 |
    strawberries | Strawberries | 1 cup | 49 | 1 | 12 | 0.5 | 3 | 7.4 | 0 | 2 |
    blueberries | Blueberries | 1 cup | 84 | 1.1 | 21 | 0.5 | 3.6 | 15 | 0 | 1 |
    raspberries | Raspberries | 1 cup | 64 | 1.5 | 15 | 0.8 | 8 | 5.4 | 0 | 1 |
    watermelon | Watermelon | 1 cup | 46 | 0.9 | 11.5 | 0.2 | 0.6 | 9.4 | 0 | 2 |
    pineapple | Pineapple | 1 cup | 82 | 0.9 | 22 | 0.2 | 2.3 | 16 | 0 | 2 |
    mango | Mango | 1 cup | 99 | 1.4 | 25 | 0.6 | 2.6 | 23 | 0.2 | 2 |
    kiwi | Kiwi | 1 fruit | 42 | 0.8 | 10 | 0.4 | 2.1 | 6.2 | 0 | 2 |
    cherries | Cherries | 1 cup | 97 | 1.6 | 25 | 0.3 | 3.2 | 20 | 0.1 | 0 |
    dates | Dates | 2 medjool | 133 | 0.9 | 36 | 0.1 | 3.2 | 32 | 0 | 0 |
    raisins | Raisins | small box (40 g) | 120 | 1.3 | 32 | 0.2 | 1.6 | 25 | 0 | 5 |
    avocado | Avocado | 1/2 fruit | 120 | 1.5 | 6.4 | 11 | 5 | 0.5 | 1.6 | 5 |
    milk | Milk, 2% | 1 cup | 120 | 8 | 12 | 4.8 | 0 | 12 | 3.1 | 115 | dairy
    milk-whole | Milk, whole | 1 cup | 149 | 7.7 | 12 | 8 | 0 | 12 | 4.6 | 105 | dairy
    milk-skim | Milk, skimmed | 1 cup | 83 | 8.3 | 12 | 0.2 | 0 | 12 | 0.1 | 103 | dairy
    oat-milk | Oat drink | 1 cup | 120 | 3 | 16 | 5 | 2 | 7 | 0.5 | 100 | gluten
    soy-milk | Soy drink, no sugar | 1 cup | 80 | 7 | 4 | 4 | 1 | 1 | 0.5 | 90 | soy
    almond-milk | Almond drink, no sugar | 1 cup | 35 | 1 | 1.5 | 3 | 0.5 | 0 | 0.2 | 170 | nuts
    coffee | Coffee, black | 1 cup | 2 | 0.3 | 0 | 0 | 0 | 0 | 0 | 5 |
    espresso | Espresso | 1 shot | 3 | 0.1 | 0.5 | 0.1 | 0 | 0 | 0 | 4 |
    latte | Latte | 12 oz | 150 | 8 | 13 | 6 | 0 | 12 | 3.5 | 115 | dairy
    cappuccino | Cappuccino | 12 oz | 110 | 6 | 9 | 5 | 0 | 8 | 2.8 | 85 | dairy
    flat-white | Flat white | 8 oz | 120 | 6 | 9 | 6 | 0 | 9 | 3.5 | 90 | dairy
    tea | Tea, plain | 1 cup | 2 | 0 | 0.7 | 0 | 0 | 0 | 0 | 7 |
    hot-chocolate | Hot chocolate | 1 cup | 190 | 9 | 27 | 6 | 2.5 | 24 | 3.6 | 110 | dairy
    sugar | Sugar | 1 tsp | 16 | 0 | 4.2 | 0 | 0 | 4.2 | 0 | 0 |
    orange-juice | Orange juice | 1 cup | 110 | 1.7 | 26 | 0.5 | 0.5 | 21 | 0.1 | 2 |
    apple-juice | Apple juice | 1 cup | 114 | 0.2 | 28 | 0.3 | 0.5 | 24 | 0 | 10 |
    smoothie | Fruit smoothie | 12 oz | 200 | 3 | 46 | 1 | 4 | 36 | 0.3 | 25 |
    soda | Soda | 12 oz can | 140 | 0 | 39 | 0 | 0 | 39 | 0 | 45 |
    diet-soda | Soda, no sugar | 12 oz can | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 40 |
    sports-drink | Sports drink | 500 ml bottle | 130 | 0 | 33 | 0 | 0 | 31 | 0 | 230 |
    energy-drink | Energy drink | 250 ml can | 112 | 1 | 28 | 0 | 0 | 27 | 0 | 100 |
    beer | Beer | 12 oz | 150 | 1.6 | 13 | 0 | 0 | 0 | 0 | 14 | gluten
    beer-free | Beer, no alcohol | 12 oz | 85 | 0.5 | 18 | 0.3 | 0 | 8 | 0 | 15 | gluten
    wine | Wine | 5 oz glass | 125 | 0.1 | 4 | 0 | 0 | 1 | 0 | 6 |
    spirit | Spirit, plain | 1.5 oz shot | 97 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
    chicken-breast | Chicken breast, grilled | 100 g | 165 | 31 | 0 | 3.6 | 0 | 0 | 1 | 74 | meat
    chicken-thigh | Chicken thigh, no skin | 100 g | 180 | 25 | 0 | 8 | 0 | 0 | 2.3 | 105 | meat
    chicken-nuggets | Chicken nuggets | 6 pieces | 280 | 14 | 17 | 17 | 1 | 0 | 3 | 520 | meat gluten
    turkey-breast | Turkey breast, roasted | 100 g | 147 | 30 | 0 | 2 | 0 | 0 | 0.6 | 99 | meat
    ham | Ham, sliced | 2 slices | 70 | 10 | 1 | 2.5 | 0 | 0.5 | 0.8 | 600 | meat
    bacon | Bacon, cooked | 2 slices | 90 | 6 | 0.2 | 7 | 0 | 0 | 2.4 | 350 | meat
    sausage | Sausage, pork | 1 link (75 g) | 230 | 13 | 1.5 | 19 | 0 | 0.5 | 6.5 | 600 | meat
    beef | Ground beef, cooked | 100 g | 250 | 26 | 0 | 15 | 0 | 0 | 6 | 72 | meat
    steak | Steak, sirloin | 150 g | 300 | 40 | 0 | 15 | 0 | 0 | 6 | 85 | meat
    pork-chop | Pork chop, grilled | 1 chop (150 g) | 290 | 39 | 0 | 14 | 0 | 0 | 4.8 | 90 | meat
    meatballs | Meatballs | 4 medium | 280 | 17 | 9 | 19 | 1 | 2 | 7 | 620 | meat gluten egg
    salmon | Salmon, baked | 100 g | 208 | 22 | 0 | 13 | 0 | 0 | 2.6 | 60 | fish
    smoked-salmon | Smoked salmon | 60 g | 70 | 11 | 0 | 2.6 | 0 | 0 | 0.6 | 400 | fish
    tuna | Tuna, canned in water | 1 can | 120 | 26 | 0 | 1 | 0 | 0 | 0.2 | 340 | fish
    cod | Cod, baked | 150 g | 155 | 34 | 0 | 1.3 | 0 | 0 | 0.3 | 115 | fish
    shrimp | Shrimp, cooked | 100 g | 99 | 24 | 0.2 | 0.3 | 0 | 0 | 0.1 | 111 | fish
    fish-fingers | Fish fingers | 4 pieces | 230 | 13 | 21 | 10 | 1.5 | 1 | 1.5 | 380 | fish gluten
    tofu | Tofu, firm | 100 g | 145 | 16 | 3 | 9 | 2.3 | 0.6 | 1.3 | 14 | soy
    tempeh | Tempeh | 100 g | 192 | 20 | 8 | 11 | 5 | 0 | 2.5 | 9 | soy
    falafel | Falafel | 4 pieces | 225 | 9 | 22 | 12 | 5 | 1.5 | 1.6 | 400 |
    veggie-burger | Veggie burger patty | 1 patty | 125 | 11 | 10 | 4.5 | 4 | 1 | 0.7 | 400 | soy gluten
    rice | White rice, cooked | 1 cup | 205 | 4.3 | 45 | 0.4 | 0.6 | 0.1 | 0.1 | 2 |
    brown-rice | Brown rice, cooked | 1 cup | 215 | 5 | 45 | 1.8 | 3.5 | 0.7 | 0.4 | 10 |
    fried-rice | Fried rice with egg | 1 cup | 240 | 6 | 42 | 5 | 1.4 | 1 | 1 | 620 | egg soy
    pasta | Pasta, cooked | 1 cup | 220 | 8 | 43 | 1.3 | 2.5 | 0.8 | 0.2 | 1 | gluten
    pasta-whole | Pasta, whole wheat, cooked | 1 cup | 175 | 7.5 | 37 | 0.8 | 6 | 1 | 0.1 | 4 | gluten
    noodles | Egg noodles, cooked | 1 cup | 220 | 7 | 40 | 3.3 | 2 | 0.6 | 0.7 | 8 | gluten egg
    couscous | Couscous, cooked | 1 cup | 176 | 6 | 36 | 0.3 | 2.2 | 0.2 | 0 | 8 | gluten
    quinoa | Quinoa, cooked | 1 cup | 220 | 8 | 39 | 3.6 | 5 | 1.6 | 0.4 | 13 |
    potato | Potato, baked | 1 medium | 160 | 4.3 | 37 | 0.2 | 3.8 | 2 | 0 | 17 |
    potato-boiled | Potatoes, boiled | 1 cup | 135 | 3 | 31 | 0.2 | 2.8 | 1.3 | 0 | 8 |
    mashed-potato | Mashed potato with butter | 1 cup | 235 | 4 | 35 | 9 | 3 | 3 | 5.5 | 650 | dairy
    fries | French fries | medium portion | 365 | 4 | 48 | 17 | 4.5 | 0.3 | 2.7 | 250 |
    sweet-potato | Sweet potato, baked | 1 medium | 105 | 2.3 | 24 | 0.2 | 3.8 | 7.4 | 0 | 41 |
    tortilla | Flour tortilla | 1 medium | 145 | 4 | 25 | 3.5 | 1.5 | 1 | 1 | 330 | gluten
    beans | Black beans | 1 cup | 225 | 15 | 41 | 0.9 | 15 | 0.6 | 0.2 | 2 |
    baked-beans | Baked beans in tomato | 1 cup | 240 | 12 | 47 | 1 | 11 | 19 | 0.2 | 870 |
    chickpeas | Chickpeas, cooked | 1 cup | 269 | 14.5 | 45 | 4.2 | 12.5 | 8 | 0.4 | 11 |
    lentils | Lentils, cooked | 1 cup | 230 | 18 | 40 | 0.8 | 15.6 | 3.6 | 0.1 | 4 |
    peas | Green peas | 1 cup | 134 | 8.6 | 25 | 0.4 | 8.8 | 9.5 | 0.1 | 5 |
    edamame | Edamame | 1 cup | 188 | 18 | 14 | 8 | 8 | 3.4 | 1 | 9 | soy
    sweetcorn | Sweetcorn | 1 cup | 143 | 5 | 31 | 2.2 | 3.6 | 6.8 | 0.3 | 2 |
    salad | Green salad, no dressing | 2 cups | 20 | 1.4 | 4 | 0.2 | 2 | 1.6 | 0 | 20 |
    greek-salad | Greek salad | 1 bowl | 240 | 7 | 12 | 19 | 3 | 7 | 7 | 650 | dairy
    caesar | Caesar salad with chicken | 1 bowl | 470 | 35 | 12 | 31 | 3 | 3 | 7 | 950 | meat dairy gluten egg fish
    coleslaw | Coleslaw | 1/2 cup | 150 | 1 | 13 | 10.5 | 1.5 | 11 | 1.6 | 200 | egg
    broccoli | Broccoli, steamed | 1 cup | 55 | 3.7 | 11 | 0.6 | 5.1 | 2.2 | 0.1 | 64 |
    carrots | Carrots | 1 cup | 50 | 1.1 | 12 | 0.3 | 3.6 | 6 | 0 | 84 |
    tomato | Tomato | 1 medium | 22 | 1.1 | 4.8 | 0.2 | 1.5 | 3.2 | 0 | 6 |
    cucumber | Cucumber | 1 cup | 16 | 0.7 | 3.8 | 0.1 | 0.5 | 1.7 | 0 | 2 |
    bell-pepper | Bell pepper | 1 medium | 31 | 1.2 | 7 | 0.4 | 2.5 | 5 | 0 | 5 |
    spinach | Spinach, cooked | 1 cup | 41 | 5.3 | 6.8 | 0.5 | 4.3 | 0.8 | 0.1 | 126 |
    cauliflower | Cauliflower, steamed | 1 cup | 29 | 2.3 | 5 | 0.6 | 2.9 | 2.6 | 0.1 | 19 |
    zucchini | Zucchini, cooked | 1 cup | 27 | 2 | 5 | 0.6 | 1.8 | 3 | 0.1 | 5 |
    mushrooms | Mushrooms, cooked | 1 cup | 44 | 3.4 | 8 | 0.7 | 3.4 | 3.7 | 0.1 | 3 |
    olive-oil | Olive oil | 1 tbsp | 120 | 0 | 0 | 13.5 | 0 | 0 | 1.9 | 0 |
    mayonnaise | Mayonnaise | 1 tbsp | 94 | 0.1 | 0.1 | 10.3 | 0 | 0.1 | 1.6 | 88 | egg
    ketchup | Ketchup | 1 tbsp | 17 | 0.2 | 4.7 | 0 | 0 | 3.6 | 0 | 154 |
    ranch | Ranch dressing | 2 tbsp | 130 | 0.4 | 2 | 13.5 | 0 | 1.4 | 2.1 | 270 | dairy egg
    vinaigrette | Vinaigrette | 2 tbsp | 120 | 0 | 3 | 12 | 0 | 2 | 1.8 | 250 |
    tomato-sauce | Tomato pasta sauce | 1/2 cup | 70 | 2 | 11 | 2 | 2.4 | 7 | 0.3 | 480 |
    pesto | Pesto | 2 tbsp | 155 | 3 | 2 | 15 | 0.5 | 0.5 | 2.7 | 300 | dairy nuts
    cheese | Cheddar cheese | 30 g | 120 | 7 | 0.9 | 10 | 0 | 0.1 | 5.7 | 195 | dairy
    mozzarella | Mozzarella | 30 g | 85 | 6.3 | 0.6 | 6.3 | 0 | 0.3 | 3.7 | 140 | dairy
    feta | Feta | 30 g | 80 | 4.3 | 1.2 | 6.4 | 0 | 1.2 | 4 | 335 | dairy
    parmesan | Parmesan, grated | 2 tbsp | 42 | 3.8 | 0.4 | 2.9 | 0 | 0.1 | 1.7 | 150 | dairy
    hummus | Hummus | 2 tbsp | 70 | 2.4 | 4.5 | 5 | 1.8 | 0.1 | 0.7 | 125 |
    guacamole | Guacamole | 2 tbsp | 45 | 0.6 | 2.5 | 4 | 1.8 | 0.2 | 0.6 | 100 |
    almonds | Almonds | small handful (28 g) | 165 | 6 | 6 | 14 | 3.5 | 1.2 | 1.1 | 0 | nuts
    walnuts | Walnuts | small handful (28 g) | 185 | 4.3 | 3.9 | 18.5 | 1.9 | 0.7 | 1.7 | 1 | nuts
    cashews | Cashews | small handful (28 g) | 157 | 5.2 | 8.6 | 12.4 | 0.9 | 1.7 | 2.2 | 3 | nuts
    peanuts | Peanuts, salted | small handful (28 g) | 166 | 7 | 6 | 14 | 2.4 | 1.2 | 2 | 115 | nuts
    trail-mix | Trail mix | small handful (40 g) | 185 | 5.5 | 18 | 12 | 2.4 | 13 | 2 | 50 | nuts
    protein-bar | Protein bar | 1 bar | 210 | 20 | 22 | 7 | 5 | 4 | 3 | 200 | dairy soy
    granola-bar | Granola bar | 1 bar | 120 | 2 | 19 | 4.5 | 1.5 | 7 | 1 | 75 | gluten nuts
    protein-shake | Whey protein shake | 1 scoop with water | 120 | 24 | 3 | 1.5 | 0.5 | 2 | 0.8 | 130 | dairy
    rice-cake | Rice cake | 1 cake | 35 | 0.7 | 7.3 | 0.3 | 0.4 | 0.1 | 0.1 | 29 |
    crackers | Crackers | 5 crackers | 80 | 1.5 | 10 | 4 | 0.4 | 1.2 | 0.7 | 140 | gluten
    popcorn | Popcorn, air popped | 3 cups | 93 | 3 | 19 | 1.1 | 3.5 | 0.2 | 0.1 | 2 |
    pretzels | Pretzels | 28 g | 108 | 2.9 | 23 | 0.7 | 0.9 | 0.8 | 0.1 | 350 | gluten
    chips | Potato chips | small bag (28 g) | 150 | 2 | 15 | 10 | 1.2 | 0.1 | 1 | 150 |
    tortilla-chips | Tortilla chips | 28 g | 138 | 2 | 19 | 6.5 | 1.5 | 0.3 | 0.9 | 110 |
    sandwich | Turkey sandwich | 1 sandwich | 350 | 25 | 40 | 10 | 4 | 5 | 2.5 | 1050 | meat gluten
    grilled-cheese | Grilled cheese sandwich | 1 sandwich | 390 | 15 | 30 | 23 | 1.7 | 4 | 13 | 850 | gluten dairy
    tuna-sandwich | Tuna mayo sandwich | 1 sandwich | 400 | 22 | 36 | 18 | 3 | 4 | 2.8 | 700 | fish gluten egg
    blt | Bacon, lettuce, tomato sandwich | 1 sandwich | 430 | 16 | 36 | 24 | 3 | 5 | 6 | 950 | meat gluten egg
    wrap-chicken | Chicken wrap | 1 wrap | 430 | 28 | 42 | 16 | 3 | 4 | 4 | 980 | meat gluten
    burger | Cheeseburger | 1 burger | 540 | 30 | 40 | 28 | 2.4 | 8 | 12 | 1040 | meat dairy gluten
    hot-dog | Hot dog in a bun | 1 hot dog | 310 | 11 | 24 | 18 | 1 | 4 | 7 | 810 | meat gluten
    pizza | Pizza, cheese | 1 slice | 285 | 12 | 36 | 10.4 | 2.5 | 3.8 | 4.8 | 640 | gluten dairy
    pizza-pepperoni | Pizza, pepperoni | 1 slice | 313 | 13 | 35.5 | 13.2 | 2.6 | 3.6 | 5.8 | 760 | meat gluten dairy
    burrito | Chicken burrito | 1 burrito | 650 | 35 | 70 | 24 | 9 | 4 | 9 | 1400 | meat gluten dairy
    taco | Beef taco | 1 taco | 190 | 9 | 14 | 11 | 2 | 1 | 4 | 330 | meat dairy
    quesadilla | Cheese quesadilla | 1 whole | 480 | 20 | 40 | 27 | 3 | 2 | 14 | 1000 | gluten dairy
    sushi | Sushi roll | 8 pieces | 300 | 10 | 50 | 6 | 3 | 6 | 1 | 700 | fish soy
    ramen | Ramen | 1 bowl | 480 | 20 | 65 | 15 | 3 | 4 | 6 | 1800 | meat gluten egg soy
    pad-thai | Pad thai | 1 plate | 620 | 24 | 78 | 24 | 4 | 18 | 4 | 1500 | fish egg nuts soy
    chicken-curry | Chicken curry | 1 cup | 290 | 25 | 11 | 16 | 2.5 | 4 | 6 | 650 | meat
    stir-fry | Vegetable stir-fry | 1 cup | 130 | 4 | 14 | 7 | 4 | 6 | 1 | 480 | soy
    lasagna | Lasagna with meat | 1 piece | 340 | 20 | 30 | 15 | 2.5 | 6 | 7 | 670 | meat gluten dairy
    bolognese | Spaghetti bolognese | 1 plate | 480 | 25 | 62 | 14 | 5 | 9 | 5 | 680 | meat gluten
    mac-cheese | Macaroni and cheese | 1 cup | 380 | 15 | 47 | 15 | 2 | 7 | 8 | 860 | gluten dairy
    chili | Chili with beans | 1 cup | 260 | 19 | 24 | 10 | 8 | 5 | 4 | 850 | meat
    tomato-soup | Tomato soup | 1 cup | 90 | 2 | 19 | 1 | 1.5 | 11 | 0.2 | 480 |
    chicken-soup | Chicken noodle soup | 1 cup | 75 | 4 | 9 | 2.5 | 0.7 | 1 | 0.7 | 870 | meat gluten egg
    lentil-soup | Lentil soup | 1 cup | 160 | 9 | 26 | 2.5 | 8 | 4 | 0.4 | 600 |
    chocolate | Dark chocolate | 2 squares (20 g) | 115 | 1.6 | 9 | 8.5 | 2.2 | 5 | 4.9 | 4 | soy
    milk-chocolate | Milk chocolate | 4 squares (30 g) | 160 | 2.3 | 18 | 9 | 1 | 15 | 5.5 | 24 | dairy soy
    cookie | Chocolate chip cookie | 1 cookie | 150 | 1.7 | 20 | 7.3 | 0.8 | 11 | 3.5 | 105 | gluten dairy egg
    brownie | Brownie | 1 piece | 230 | 3 | 36 | 9 | 1.5 | 24 | 2.5 | 170 | gluten dairy egg
    muffin | Blueberry muffin | 1 medium | 375 | 5 | 53 | 16 | 1.5 | 31 | 3 | 380 | gluten dairy egg
    donut | Donut, iced | 1 donut | 270 | 4 | 31 | 15 | 1 | 15 | 6 | 220 | gluten dairy egg
    apple-pie | Apple pie | 1 slice | 300 | 2.5 | 43 | 14 | 2 | 20 | 4.7 | 250 | gluten
    cheesecake | Cheesecake | 1 slice | 320 | 5.5 | 26 | 22.5 | 0.4 | 22 | 10 | 440 | gluten dairy egg
    ice-cream | Ice cream | 1/2 cup | 140 | 2.3 | 16 | 7.3 | 0.5 | 14 | 4.5 | 53 | dairy
    sorbet | Sorbet | 1/2 cup | 110 | 0 | 28 | 0 | 0.5 | 24 | 0 | 10 |
    gummies | Fruit gummies | 10 pieces | 100 | 2 | 23 | 0 | 0 | 14 | 0 | 10 | meat
    """
}
