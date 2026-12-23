import Foundation

/// The skin diary's sections and chips, in the order the form shows them.
nonisolated enum DiaryConfig {
    static let noteLimit = 200
    static let notePrompt = "Wash, toner, moisturiser, sunscreen…"

    static let skin: [DiaryOption] = [
        DiaryOption(id: "normal", title: "Normal", symbol: "face.smiling", icon: "ic-skin-normal", tint: .sky),
        DiaryOption(id: "fine", title: "Fine", symbol: "hand.thumbsup", icon: "ic-skin-fine", tint: .sage),
        DiaryOption(id: "great", title: "Great", symbol: "sparkles", icon: "ic-skin-great", tint: .blush),
    ]
    static let concerns: [DiaryOption] = [
        DiaryOption(id: "acne", title: "Acne", symbol: "circle.grid.3x3", icon: "ic-acne", tint: .blush),
        DiaryOption(id: "dark-circles", title: "Dark Circles", symbol: "eye", icon: "ic-dark-circles", tint: .sky),
        DiaryOption(id: "wrinkles", title: "Wrinkles", symbol: "water.waves", icon: "ic-lines-forehead", tint: .peach),
        DiaryOption(id: "dryness", title: "Dryness", symbol: "leaf", icon: "ic-dry", tint: .butter),
        DiaryOption(id: "dullness", title: "Dullness", symbol: "cloud", icon: "ic-dull", tint: .sage),
    ]
    /// Severity steps for a picked concern.
    static let severity = ["Mild", "Moderate", "Severe"]
    static let sleep: [DiaryOption] = [
        DiaryOption(id: "under4", title: "Less than 4 hours", symbol: "moon.zzz", icon: "ic-sleep-1", tint: .sky),
        DiaryOption(id: "4to6", title: "4–6 hours", symbol: "moon", icon: "ic-sleep-2", tint: .sky),
        DiaryOption(id: "6to8", title: "6–8 hours", symbol: "moon.stars", icon: "ic-sleep-3", tint: .sage),
        DiaryOption(id: "over8", title: "More than 8 hours", symbol: "bed.double", icon: "ic-sleep-4", tint: .sage),
    ]
    static let routine: [DiaryOption] = [
        DiaryOption(id: "face-yoga", title: "Face Yoga", symbol: "figure.mind.and.body", icon: "ic-face-yoga", tint: .peach),
        DiaryOption(id: "sunscreen", title: "Sunscreen", symbol: "sun.max", icon: "ic-sunscreen", tint: .butter),
        DiaryOption(id: "mask", title: "Facial Mask", symbol: "theatermasks", icon: "ic-mask", tint: .blush),
        DiaryOption(id: "cleanser", title: "Cleanser", symbol: "drop", icon: "ic-cleanser", tint: .sky),
        DiaryOption(id: "lotion", title: "Lotion", symbol: "humidity", icon: "ic-cream", tint: .sage),
    ]
    static let other: [DiaryOption] = [
        DiaryOption(id: "alcohol", title: "Alcohol", symbol: "wineglass", icon: "ic-wine", tint: .blush),
        DiaryOption(id: "sweets", title: "Sweets", symbol: "birthday.cake", icon: "ic-cupcake", tint: .peach),
        DiaryOption(id: "spicy", title: "Spicy", symbol: "flame", icon: "ic-chili", tint: .peach),
        DiaryOption(id: "period", title: "Period", symbol: "calendar", icon: "ic-period", tint: .blush),
        DiaryOption(id: "sunlight", title: "Sunlight", symbol: "sun.horizon", icon: "ic-sun", tint: .butter),
    ]

    static let everything: [DiaryOption] = skin + concerns + sleep + routine + other

    static func option(_ id: String) -> DiaryOption? {
        everything.first { $0.id == id }
    }
}
