import Foundation

enum ChallengeCatalog {
    static let days = 10

    static let all: [Challenge] = [
        Challenge(
            id: "fizz-free", title: "Fizz-Free Fox", tagline: "Swap sugary drinks for the real thing",
            critterID: "fox", color: 0xF2675A,
            intro: "Ten days without sugary drinks. Water, tea and coffee are all fine; juice, soda and lemonade wait until you are done.",
            benefits: [
                ChallengeBenefit(symbol: "mouth", title: "Happier teeth", text: "Less sugar means fewer acid attacks on your enamel."),
                ChallengeBenefit(symbol: "bolt.heart", title: "Steadier energy", text: "No spikes and crashes from sweet drinks."),
                ChallengeBenefit(symbol: "sparkles", title: "Brighter skin", text: "Many people notice a difference within days."),
            ],
            rule: .noSugar
        ),
        Challenge(
            id: "cozy-calm", title: "Cozy Koala", tagline: "Ten calm days without caffeine",
            critterID: "koala", color: 0x7A8FA6,
            intro: "Give your body a break from caffeine. Herbal tea, decaf and water keep you going while you reset.",
            benefits: [
                ChallengeBenefit(symbol: "moon.zzz", title: "Deeper sleep", text: "Caffeine can linger for hours; without it, nights get easier."),
                ChallengeBenefit(symbol: "heart", title: "Calmer heart", text: "Fewer jitters and a steadier pulse."),
                ChallengeBenefit(symbol: "drop", title: "Better hydration", text: "Every cup now counts fully towards your goal."),
            ],
            rule: .noCaffeine
        ),
        Challenge(
            id: "mocktail", title: "Mocktail Moose", tagline: "Ten days of alcohol-free sips",
            critterID: "moose", color: 0x8B5BD6,
            intro: "Skip alcohol for ten days. Sparkling water with fruit makes a fine evening drink.",
            benefits: [
                ChallengeBenefit(symbol: "moon.stars", title: "Restful nights", text: "Sleep without alcohol is more refreshing."),
                ChallengeBenefit(symbol: "drop.triangle", title: "Less dehydration", text: "Alcohol makes you lose water; skipping it helps you keep up."),
                ChallengeBenefit(symbol: "face.smiling", title: "Brighter mornings", text: "Wake up clear-headed every day."),
            ],
            rule: .noAlcohol
        ),
        Challenge(
            id: "early-bird", title: "Early Rooster", tagline: "Start every morning with a glass",
            critterID: "rooster", color: 0xE9A92E,
            intro: "Drink something before 10 in the morning, ten days in a row. A glass by the bed makes it easy.",
            benefits: [
                ChallengeBenefit(symbol: "sunrise", title: "A fresh start", text: "You wake up a little dry; a morning glass fixes that."),
                ChallengeBenefit(symbol: "brain.head.profile", title: "Sharper focus", text: "Even mild dehydration dulls concentration."),
                ChallengeBenefit(symbol: "chart.line.uptrend.xyaxis", title: "Easier goals", text: "An early start spreads your drinks across the day."),
            ],
            rule: .earlyStart(beforeHour: 10)
        ),
    ]

    static func challenge(_ id: String) -> Challenge? {
        all.first { $0.id == id }
    }
}
