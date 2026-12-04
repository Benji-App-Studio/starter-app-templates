import Foundation

/// Every character in the order they are collected. The first daily one is unlocked from the start.
/// Images live in `Assets.xcassets/Characters` as `char-<id>`.
enum CritterCatalog {
    static let starterID = "pip"

    static let daily: [Critter] = [
        Critter(id: "pip", name: "Pip Otter", kind: .daily, line: "Your first sip buddy, scarf always on."),
        Critter(id: "penguin", name: "Pebble Penguin", kind: .daily, line: "Keeps cool in a woolly hat."),
        Critter(id: "frog", name: "Fern Frog", kind: .daily, line: "Loves a rainy day and a full glass."),
        Critter(id: "duckling", name: "Dot Duckling", kind: .daily, line: "Splashes in every puddle."),
        Critter(id: "axolotl", name: "Lulu Axolotl", kind: .daily, line: "Smiles all day underwater."),
        Critter(id: "seal", name: "Sunny Seal", kind: .daily, line: "Never swims without a float."),
        Critter(id: "turtle", name: "Tully Turtle", kind: .daily, line: "Slow sips, steady streaks."),
        Critter(id: "walrus", name: "Wally Walrus", kind: .daily, line: "Shades on, ice cubes in."),
        Critter(id: "capybara", name: "Coco Capybara", kind: .daily, line: "Calm as a hot spring."),
        Critter(id: "flamingo", name: "Flora Flamingo", kind: .daily, line: "Stands tall, drinks plenty."),
        Critter(id: "hippo", name: "Hugo Hippo", kind: .daily, line: "Goggles ready for a dive."),
        Critter(id: "beaver", name: "Benny Beaver", kind: .daily, line: "Builds habits one glass at a time."),
        Critter(id: "finch", name: "Plum Finch", kind: .daily, line: "Sings when the goal is met."),
        Critter(id: "monkey", name: "Mango Monkey", kind: .daily, line: "Swings by for a juicy break."),
        Critter(id: "badger", name: "Basil Badger", kind: .daily, line: "Digs deep, drinks deeper."),
        Critter(id: "bear", name: "Bruno Bear", kind: .daily, line: "A big hug and a big glass."),
    ]

    static let challenge: [Critter] = [
        Critter(id: "fox", name: "Fizz-Free Fox", kind: .challenge, line: "Ten days without sugary drinks."),
        Critter(id: "koala", name: "Cozy Koala", kind: .challenge, line: "Ten days without caffeine."),
        Critter(id: "moose", name: "Mocktail Moose", kind: .challenge, line: "Ten days without alcohol."),
        Critter(id: "rooster", name: "Early Rooster", kind: .challenge, line: "Ten mornings with an early glass."),
    ]

    static let all = daily + challenge

    static func critter(_ id: String) -> Critter {
        all.first { $0.id == id } ?? daily[0]
    }

    /// Daily characters a free install can collect before Pro is needed.
    static let freeDailyCount = 4
}
