import Foundation

extension Lesson {
    /// All lessons. General knowledge in plain words; no cure, no promise. Add your own at the end of a topic.
    static let all: [Lesson] = [
        Lesson(id: "calories", topic: .nutrition, title: "What a calorie is", isPremium: false, text: [
            "A calorie measures energy. Your body uses it all day, also when you sleep: for your heart, your brain, for keeping warm.",
            "Eat more than you use, and the rest is stored. Eat less, and your body takes from the store. One day does not decide that. The sum of many days does.",
            "So a big dinner is not a mistake. It is one bite in a long row of donuts.",
        ], today: "Log everything you eat today, also the small things. Change nothing yet. Just look."),
        Lesson(id: "protein", topic: .nutrition, title: "Protein keeps you full", helpsWith: ["hunger"], text: [
            "Of the three macros, protein keeps most people full for the longest time. It also helps you keep muscle when you lose weight.",
            "You find it in eggs, yogurt, fish, chicken, beans, lentils and tofu.",
            "It works best when each meal has some, not when it all comes at dinner.",
        ], today: "Put one food with protein in your next meal: an egg, a pot of yogurt, a cup of beans."),
        Lesson(id: "fibre", topic: .nutrition, title: "The quiet power of fibre", helpsWith: ["hunger"], text: [
            "Fibre is the part of plants that you don't digest. It makes food bulky, so you are full with fewer calories, and it is good for your gut.",
            "Vegetables, fruit with its skin, beans, oats and whole grain bread have a lot of it.",
            "Add it step by step and drink enough. A sudden change can give you a bloated stomach.",
        ], today: "Swap one white food for its whole grain brother: bread, pasta or rice."),
        Lesson(id: "labels", topic: .nutrition, title: "Read a label in ten seconds", text: [
            "First look at the serving size. The numbers next to it count for that amount, and packs often hold two or three.",
            "Then look at the calories for what you will really eat.",
            "Last, the first three ingredients. They are the main part of the food: the list goes from most to least.",
        ], today: "Take one thing from your kitchen and find its serving size. Is it what you expected?"),

        Lesson(id: "small-start", topic: .habits, title: "Start too small to fail", isPremium: false, text: [
            "Big plans need a good day. Small ones also work on a bad day, and bad days decide if a habit stays.",
            "So make the first step almost silly: log one meal, drink one glass, walk five minutes.",
            "When the small step is normal, it grows by itself.",
        ], today: "Choose the smallest version of what you want to do, and do it once."),
        Lesson(id: "anchor", topic: .habits, title: "Tie it to something you do", text: [
            "A new habit is easy to forget. An old one is not. So put the new one right behind the old one.",
            "\"After I pour my coffee, I log my breakfast.\" The coffee reminds you, every day, for free.",
            "Say the sentence once in your own words. A clear place and moment work better than \"more often\".",
        ], today: "Finish this sentence: after I …, I log my meal."),
        Lesson(id: "kitchen", topic: .habits, title: "Let your kitchen help", helpsWith: ["seeingfood"], text: [
            "We eat what we see. That is not weakness; it is how eyes and hunger work together.",
            "So let the good things stand in front: fruit on the table, water on the desk, cut vegetables at eye height in the fridge.",
            "And put the things you eat without thinking in a closed cupboard, not on the counter.",
        ], today: "Move one thing. What you want to eat more of goes to the front."),
        Lesson(id: "never-twice", topic: .habits, title: "Don't miss twice", text: [
            "You will miss a day. Everyone does, and one missed day changes almost nothing.",
            "Two in a row is where a habit begins to fade. So there is only one rule: come back on the next day, with the smallest step.",
            "No catching up, no punishment meal. The plate is new each morning.",
        ], today: "Decide now what your smallest step is for a day when nothing works."),

        Lesson(id: "stress-hunger", topic: .stress, title: "Why stress makes you hungry", isPremium: false, helpsWith: ["stress"], text: [
            "Under stress your body asks for quick energy. That is why it wants sugar and fat, not carrots.",
            "Food does help, for some minutes. Then the stress is still there.",
            "You don't need to forbid it. It is enough to put a small pause between the feeling and the food, and then decide.",
        ], today: "Next time, drink a glass of water and wait for two minutes before you open the cupboard."),
        Lesson(id: "breathing", topic: .stress, title: "A breath before the bite", helpsWith: ["stress", "strongemotions"], text: [
            "Slow breathing out tells your body that the danger is over. The pulse goes down, and so does the rush to the kitchen.",
            "Breathe in while you count to four, and out while you count to six. Five times is enough.",
            "If you still want to eat after that, eat. But now it is you who decides.",
        ], today: "Do five slow breaths before one meal today."),
        Lesson(id: "feelings", topic: .stress, title: "Name the feeling", helpsWith: ["strongemotions"], text: [
            "\"I am hungry\" is sometimes \"I am sad\", \"I am angry\" or \"I am tired\" in disguise.",
            "Ask: would I eat an apple now? If yes, it is hunger. If only chocolate will do, it is probably something else.",
            "Say the word for the feeling, aloud or on paper. Feelings with a name get smaller. If they stay heavy for weeks, talk to someone you trust or to a doctor.",
        ], today: "Before one snack, say in one word how you feel."),
        Lesson(id: "other-comfort", topic: .stress, title: "A list that is not food", helpsWith: ["boredom", "stress"], text: [
            "When you are stressed you take what comes first to mind. If food is the only idea, food it is.",
            "So write a short list on a calm day: call a friend, a warm shower, a walk around the house, one song with the door closed.",
            "Put it where you go when you want a snack.",
        ], today: "Write three things that help you and that you can do in ten minutes."),

        Lesson(id: "scale", topic: .motivation, title: "Why the scale jumps", isPremium: false, text: [
            "Your weight can move by one or two kilos from one day to the next. That is water, salt, food on its way, and for many women the cycle. It is not fat.",
            "So one number says little. A row of numbers says a lot.",
            "Weigh yourself at the same time of the day, and look at the line, not at the last dot.",
        ], today: "If you weigh yourself, do it in the morning, before breakfast. Then forget the number until next time."),
        Lesson(id: "plateau", topic: .motivation, title: "When nothing moves", text: [
            "Almost everybody who loses weight has weeks when the scale stands still. A lighter body also needs a little less energy.",
            "Before you change the plan, look at your log for some days. Oil, drinks and bites while cooking are easy to forget.",
            "If three or four weeks stand still, answer the questions again with your weight of today. Your donut gets its new size.",
        ], today: "Log the oil in the pan today. Just to see it."),
        Lesson(id: "other-wins", topic: .motivation, title: "Wins that don't weigh anything", text: [
            "Weight is slow and a little moody. Other things change earlier: you sleep better, the stairs are easier, the afternoon is less heavy.",
            "They count, and they keep you going when the scale does not.",
            "Nobody claps for them, so you have to notice them yourself.",
        ], today: "Name one thing that is easier than a month ago."),
        Lesson(id: "social", topic: .motivation, title: "Eating with others", text: [
            "Dinner with friends is not a test. Nobody gains weight from one evening.",
            "Three things help: don't arrive starving, put what you like most on the plate first, and eat slowly, because you are there to talk.",
            "Log it the next morning, roughly. A rough number is better than an empty day.",
        ], today: "Think of your next meal with others. What are you looking forward to most? Eat that, and enjoy it."),

        Lesson(id: "real-hunger", topic: .change, title: "Two kinds of hunger", helpsWith: ["hunger", "boredom"], text: [
            "Body hunger comes slowly. Many foods sound good, and it stops when you are full.",
            "Head hunger comes at once. It wants one special thing, and it does not stop at full.",
            "Both are normal. But only the first one needs a meal. The second one often needs a break.",
        ], today: "Before you eat, ask once: stomach or head?"),
        Lesson(id: "craving", topic: .change, title: "A craving is a wave", helpsWith: ["seeingfood", "strongemotions"], text: [
            "A craving feels as if it will grow for ever. It does not. It comes up, stands for some minutes and goes down again.",
            "You don't have to fight it. Do something with your hands for ten minutes and look again.",
            "And if you still want it, have a real portion, on a plate, sitting down. That is not losing. That is eating.",
        ], today: "Set a timer for ten minutes with your next craving. Then decide."),
        Lesson(id: "slow", topic: .change, title: "Full comes late", helpsWith: ["hunger"], text: [
            "Your stomach needs time to tell your head that it is full, about twenty minutes. Who eats in five is always too fast for it.",
            "Put the fork down between bites. Drink a little. Talk.",
            "Then wait for some minutes before you take more. The pot does not run away.",
        ], today: "Eat one meal today without a screen."),
        Lesson(id: "boredom", topic: .change, title: "The fridge is not a friend", helpsWith: ["boredom"], text: [
            "When there is nothing to do, eating is something to do. Ten minutes later there is again nothing to do.",
            "Look at the clock when it happens. For most people it is the same hour each day, often in the late afternoon or in the evening.",
            "Put something small there: a walk, a call, a tea, one shelf to tidy up.",
        ], today: "Find your hour. What could stand there instead?"),

        Lesson(id: "sleep-hunger", topic: .sleep, title: "Tired people eat more", text: [
            "After a short night most people are hungrier, above all for sweet and fatty food. It is not your will. It is your body looking for energy.",
            "So sleep is a part of eating well, maybe the nicest one.",
            "Most adults need seven hours or more.",
        ], today: "Go to bed 30 minutes earlier tonight."),
        Lesson(id: "evening", topic: .sleep, title: "The last meal of the day", text: [
            "A very big dinner right before bed makes many people sleep badly. So does going to bed hungry.",
            "Try to have dinner two or three hours before you sleep. If you are hungry later, take something small, like yogurt or a banana.",
            "What matters is the sum of the day, not the hour on the clock.",
        ], today: "Look at your log: how much of your donut do you eat after dinner?"),
        Lesson(id: "coffee", topic: .sleep, title: "Coffee has a long tail", text: [
            "Five or six hours after a coffee, half of its caffeine is still in your body. So a cup at four is half a cup at ten.",
            "Cola, energy drinks and black tea count too.",
            "If you sleep badly, this is the easiest thing to try first.",
        ], today: "Have your last caffeine before two in the afternoon."),
        Lesson(id: "wind-down", topic: .sleep, title: "A soft landing", text: [
            "Sleep does not start with the light off. It starts an hour earlier, when the day gets slower.",
            "Dim the light, put the phone away, and do the same two or three things each evening. Your body learns the order.",
            "A cool, dark room helps more than any tea.",
        ], today: "Choose the two things that end your day, and do them in the same order tonight."),
    ]
}
