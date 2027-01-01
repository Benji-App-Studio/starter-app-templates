import Foundation

/// Every tip, and the three a day that come in the bottle. Copy is general wellness information, not medical advice.
enum TipCatalog {
    static let perDay = 3

    private static let desk = ("tip-desk", UInt32(0xF7EDB8))
    private static let bottle = ("tip-bottle", UInt32(0xCDEBDD))
    private static let jar = ("tip-jar", UInt32(0xFBE0CC))
    private static let clock = ("tip-clock", UInt32(0xCFE9F5))
    private static let fruit = ("tip-fruit", UInt32(0xF7D8D6))
    private static let phone = ("tip-phone", UInt32(0xDCDDFA))

    private static func tip(_ id: String, _ category: TipCategory, _ title: String, _ art: (String, UInt32), _ pages: [String]) -> Tip {
        Tip(id: id, category: category, title: title, pages: pages, art: art.0, tint: art.1)
    }

    static let all: [Tip] = [
        tip("why-water", .hydration, "Why your body loves water", clock, [
            "About half of your body is water. It carries nutrients, cushions joints and keeps your temperature steady.",
            "You lose some all day through breath, skin and bathroom breaks, so it needs topping up little and often.",
        ]),
        tip("thirst-late", .hydration, "Thirst arrives late", bottle, [
            "By the time you feel thirsty, your body has already been running a little low for a while.",
            "Small regular sips beat one big catch-up glass in the evening.",
        ]),
        tip("signs", .hydration, "Signs you need a drink", phone, [
            "A dull headache, tiredness, dry lips or dark yellow pee are common hints that you are behind.",
            "Pale straw-coloured pee usually means you are doing fine.",
        ]),
        tip("food-water", .hydration, "You eat water too", fruit, [
            "Fruit, vegetables and soup can cover a good share of your daily water.",
            "Watermelon, cucumber, oranges and strawberries are mostly water.",
        ]),
        tip("hot-days", .hydration, "Hot days need more", clock, [
            "Heat and humidity make you sweat more, even when you sit still.",
            "On warm days, raise your goal a little and keep a bottle in sight.",
        ]),
        tip("wfh", .lifehacks, "Working from home? Keep a glass in reach", desk, [
            "At home there is no walk to the cooler, so drinks are easy to forget.",
            "Put a full glass next to your keyboard and refill it every time you get up.",
        ]),
        tip("bedside", .lifehacks, "A glass by the bed", bottle, [
            "Leave a bottle on your bedside table and drink a few sips as soon as you wake up.",
            "It is the easiest first drink of the day, and it counts.",
        ]),
        tip("habit-stack", .lifehacks, "Pair water with habits", clock, [
            "Drink a glass right after something you already do every day: brushing teeth, making coffee, starting a meeting.",
            "Linking a new habit to an old one makes it stick.",
        ]),
        tip("reminders", .lifehacks, "Let reminders do the remembering", phone, [
            "Gentle reminders at steady intervals keep you on track without thinking about it.",
            "Set them to fit your day in Settings, from your first glass to your last.",
        ]),
        tip("bottle-size", .lifehacks, "Know your bottle", bottle, [
            "If your bottle holds 500 ml, four of them already make two litres.",
            "Set its size once in your drinks list and log it with one tap.",
        ]),
        tip("infused", .sips, "Infuse your water", jar, [
            "Add slices of lemon, lime, cucumber or a few berries to a jug of water and leave it in the fridge.",
            "Mint and citrus make plain water feel like a treat.",
        ]),
        tip("tea-counts", .sips, "Tea counts", jar, [
            "Herbal and green teas hydrate you almost as well as water.",
            "Try them iced in summer with a squeeze of lemon.",
        ]),
        tip("coffee", .sips, "What about coffee?", desk, [
            "A cup of coffee still hydrates you, just a little less than water.",
            "Enjoy it, and follow it with a glass of water.",
        ]),
        tip("sparkling", .sips, "Sparkling is fine", jar, [
            "Sparkling water hydrates just like still water.",
            "If plain water bores you, bubbles and a slice of orange can help.",
        ]),
        tip("smoothie", .sips, "Smoothies, with care", fruit, [
            "Smoothies bring vitamins and water, but also sugar.",
            "Make them with more vegetables than fruit, and keep the glass small.",
        ]),
        tip("focus", .health, "Water and focus", desk, [
            "Even being a little dehydrated can make it harder to concentrate.",
            "A glass of water is a quick reset during a long task.",
        ]),
        tip("exercise", .health, "Drink around exercise", bottle, [
            "Have a drink before a workout, sip during it and refill afterwards.",
            "Long or sweaty sessions may call for a sports drink.",
        ]),
        tip("skin", .health, "Hydration and skin", fruit, [
            "Skin looks best when your body has enough water.",
            "Drinking well works together with sleep, sun care and a good diet.",
        ]),
        tip("sleep", .health, "Time your last glass", clock, [
            "Drink most of your water earlier in the day so it does not wake you at night.",
            "Make your last big glass a couple of hours before bed.",
        ]),
        tip("headache", .health, "Headache? Try water first", phone, [
            "Many everyday headaches ease after a glass or two of water.",
            "If one does not go away, talk to a doctor.",
        ]),
    ]

    static func tip(_ id: String) -> Tip? {
        all.first { $0.id == id }
    }

    /// The day's three tips: they rotate through the whole list, day by day.
    static func today(_ day: String = DayKey.key()) -> [Tip] {
        let date = DayKey.date(for: day)
        let index = (Calendar.current.ordinality(of: .day, in: .era, for: date) ?? 0) * perDay
        return (0..<perDay).map { all[(index + $0) % all.count] }
    }
}
