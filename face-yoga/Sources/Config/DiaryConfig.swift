import Foundation

/// The skin diary's sections and chips, in the order the form shows them.
nonisolated enum DiaryConfig {
    static let noteLimit = 200
    static let notePrompt = "Wash, toner, moisturiser, sunscreen…"

    static let skin: [DiaryOption] = [
        DiaryOption(id: "normal", title: "Normal", symbol: "face.smiling", tint: .sky),
        DiaryOption(id: "fine", title: "Fine", symbol: "hand.thumbsup", tint: .sage),
        DiaryOption(id: "great", title: "Great", symbol: "sparkles", tint: .blush),
    ]
    static let concerns: [DiaryOption] = [
        DiaryOption(id: "acne", title: "Acne", symbol: "circle.grid.3x3", tint: .blush),
        DiaryOption(id: "dark-circles", title: "Dark Circles", symbol: "eye", tint: .sky),
        DiaryOption(id: "wrinkles", title: "Wrinkles", symbol: "water.waves", tint: .peach),
        DiaryOption(id: "dryness", title: "Dryness", symbol: "leaf", tint: .butter),
        DiaryOption(id: "dullness", title: "Dullness", symbol: "cloud", tint: .sage),
    ]
    /// Severity steps for a picked concern.
    static let severity = ["Mild", "Moderate", "Severe"]
    static let sleep: [DiaryOption] = [
        DiaryOption(id: "under4", title: "Less than 4 hours", symbol: "moon.zzz", tint: .sky),
        DiaryOption(id: "4to6", title: "4–6 hours", symbol: "moon", tint: .sky),
        DiaryOption(id: "6to8", title: "6–8 hours", symbol: "moon.stars", tint: .sage),
        DiaryOption(id: "over8", title: "More than 8 hours", symbol: "bed.double", tint: .sage),
    ]
    static let routine: [DiaryOption] = [
        DiaryOption(id: "face-yoga", title: "Face Yoga", symbol: "figure.mind.and.body", tint: .peach),
        DiaryOption(id: "sunscreen", title: "Sunscreen", symbol: "sun.max", tint: .butter),
        DiaryOption(id: "mask", title: "Facial Mask", symbol: "theatermasks", tint: .blush),
        DiaryOption(id: "cleanser", title: "Cleanser", symbol: "drop", tint: .sky),
        DiaryOption(id: "lotion", title: "Lotion", symbol: "humidity", tint: .sage),
    ]
    static let other: [DiaryOption] = [
        DiaryOption(id: "alcohol", title: "Alcohol", symbol: "wineglass", tint: .blush),
        DiaryOption(id: "sweets", title: "Sweets", symbol: "birthday.cake", tint: .peach),
        DiaryOption(id: "spicy", title: "Spicy", symbol: "flame", tint: .peach),
        DiaryOption(id: "period", title: "Period", symbol: "calendar", tint: .blush),
        DiaryOption(id: "sunlight", title: "Sunlight", symbol: "sun.horizon", tint: .butter),
    ]

    static let everything: [DiaryOption] = skin + concerns + sleep + routine + other

    static func option(_ id: String) -> DiaryOption? {
        everything.first { $0.id == id }
    }
}
