/// Every badge Stridely hands out, grouped the way the Awards tab shows them.
enum AwardCatalog {
    static let sections: [AwardSection] = [
        AwardSection(id: "goal", title: "Daily goal", awards: [
            Award(id: "goal1", title: "First goal", detail: "Reach your daily goal once.", symbol: "checkmark", tier: .bronze, rule: .goalDays(1)),
            Award(id: "goal10", title: "Goal ×10", detail: "Reach your daily goal on 10 days.", symbol: "10.circle", tier: .silver, rule: .goalDays(10)),
            Award(id: "goal50", title: "Goal ×50", detail: "Reach your daily goal on 50 days.", symbol: "50.circle", tier: .gold, rule: .goalDays(50)),
            Award(id: "double", title: "Double up", detail: "Walk 200% of your goal in one day.", symbol: "multiply", tier: .silver, rule: .goalPercent(200)),
            Award(id: "triple", title: "Triple", detail: "Walk 300% of your goal in one day.", symbol: "flame", tier: .gold, rule: .goalPercent(300)),
            Award(id: "perfect", title: "Perfect week", detail: "Reach your goal every day of a calendar week.", symbol: "star", tier: .mint, rule: .perfectWeek),
        ]),
        AwardSection(id: "streak", title: "Streaks", awards: [
            Award(id: "streak3", title: "3-day streak", detail: "Reach your goal 3 days in a row.", symbol: "flame", tier: .bronze, rule: .streak(3)),
            Award(id: "streak7", title: "7-day streak", detail: "Reach your goal 7 days in a row.", symbol: "flame", tier: .silver, rule: .streak(7)),
            Award(id: "streak14", title: "14-day streak", detail: "Reach your goal 14 days in a row.", symbol: "flame", tier: .gold, rule: .streak(14)),
            Award(id: "streak30", title: "30-day streak", detail: "Reach your goal 30 days in a row.", symbol: "flame.fill", tier: .mint, rule: .streak(30)),
        ]),
        AwardSection(id: "day", title: "Big days", awards: [
            Award(id: "day5k", title: "5K day", detail: "Walk 5,000 steps in one day.", symbol: "shoeprints.fill", tier: .bronze, rule: .daySteps(5_000)),
            Award(id: "day10k", title: "10K day", detail: "Walk 10,000 steps in one day.", symbol: "shoeprints.fill", tier: .silver, rule: .daySteps(10_000)),
            Award(id: "day15k", title: "15K day", detail: "Walk 15,000 steps in one day.", symbol: "figure.walk", tier: .gold, rule: .daySteps(15_000)),
            Award(id: "day20k", title: "20K day", detail: "Walk 20,000 steps in one day.", symbol: "figure.run", tier: .mint, rule: .daySteps(20_000)),
        ]),
        AwardSection(id: "lifetime", title: "Lifetime", awards: [
            Award(id: "life100k", title: "100K steps", detail: "100,000 steps counted in Stridely.", symbol: "trophy", tier: .bronze, rule: .lifetime(100_000)),
            Award(id: "life500k", title: "Half a million", detail: "500,000 steps counted in Stridely.", symbol: "trophy", tier: .silver, rule: .lifetime(500_000)),
            Award(id: "life1m", title: "One million", detail: "1,000,000 steps counted in Stridely.", symbol: "trophy.fill", tier: .gold, rule: .lifetime(1_000_000)),
            Award(id: "life3m", title: "Three million", detail: "3,000,000 steps counted in Stridely.", symbol: "crown", tier: .mint, rule: .lifetime(3_000_000)),
        ]),
    ]

    static var all: [Award] { sections.flatMap(\.awards) }
}
