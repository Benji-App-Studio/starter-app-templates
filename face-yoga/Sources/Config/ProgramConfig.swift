import Foundation

/// The seven-day personal programme. Each day is one workout of seven moves. The days whose moves
/// match the areas picked in onboarding come first, so two people get a different week.
enum ProgramConfig {
    /// Days that open without PRO.
    static let freeDays = 2

    static let workouts: [Workout] = [
        Workout(id: "day-shaper", title: "Whole Face Shaper",
                about: "Seven moves that visit every part of the face once. A good first session: nothing is held for long and each move leads into the next.",
                benefits: ["Lifts and wakes the whole face", "Shows you the basic hand positions", "Leaves the skin warm and bright"],
                exerciseIDs: ["palm-glide", "brow-lift", "bridge-slide", "apple-lift", "eye-frame", "jaw-sweep", "feather-tap"], tint: .peach),
        Workout(id: "day-eyes", title: "Bright Eyes",
                about: "A gentle set for the eyes and the forehead above them. Keep every touch light: the skin here is the thinnest on the face.",
                benefits: ["Tones the lids and brows", "Eases a tight forehead", "Helps tired eyes look rested"],
                exerciseIDs: ["temple-circles", "brow-lift", "eye-frame", "feather-tap", "forehead-sweep", "bridge-slide", "palm-glide"], tint: .sky),
        Workout(id: "day-cheeks", title: "Cheek Lift",
                about: "The cheeks carry most of the face's expression. This set lifts them, then relaxes the lines beside the mouth.",
                benefits: ["Lifts the apples of the cheeks", "Softens smile lines", "Evens out both sides"],
                exerciseIDs: ["palm-glide", "apple-lift", "cheek-balloon", "smile-press", "kiss-hold", "feather-tap", "temple-circles"], tint: .blush),
        Workout(id: "day-jaw", title: "Jaw and Neck Sculpt",
                about: "Long, slow strokes for the lower face. Sit tall for this one: posture does half the work.",
                benefits: ["Defines the jawline", "Firms the front of the neck", "Releases a clenched jaw"],
                exerciseIDs: ["neck-stretch", "jaw-sweep", "sky-kiss", "kiss-hold", "smile-press", "jaw-sweep", "palm-glide"], tint: .sage),
        Workout(id: "day-smooth", title: "Smooth Forehead",
                about: "Strokes and holds that teach the forehead to rest. Notice if your brows creep up, and let them drop.",
                benefits: ["Relaxes frown lines", "Trains the brows to stay soft", "A calm reset for the mind"],
                exerciseIDs: ["temple-circles", "forehead-sweep", "bridge-slide", "brow-lift", "forehead-sweep", "eye-frame", "feather-tap"], tint: .butter),
        Workout(id: "day-mouth", title: "Lips and Smile",
                about: "The ring of muscle around the lips rarely gets worked on purpose. Six moves for it, and one to finish.",
                benefits: ["Tones around the lips", "Lifts the corners of the mouth", "Softens the lines beside it"],
                exerciseIDs: ["kiss-hold", "cheek-balloon", "smile-press", "apple-lift", "kiss-hold", "sky-kiss", "palm-glide"], tint: .blush),
        Workout(id: "day-glow", title: "Full Glow Flow",
                about: "The week comes together: one move for every area, played as a single slow flow.",
                benefits: ["Reviews the whole week", "Brings colour to the skin", "Ends the week relaxed"],
                exerciseIDs: ["palm-glide", "forehead-sweep", "eye-frame", "bridge-slide", "apple-lift", "jaw-sweep", "neck-stretch"], tint: .peach),
    ]

    /// The week for this person: the opening day stays first, the rest are ordered by how many of
    /// their focus areas each day covers.
    static func days(for profile: Profile) -> [Workout] {
        guard let first = workouts.first else { return [] }
        let focus = Set(profile.areas)
        let rest = workouts.dropFirst().enumerated().sorted { left, right in
            let leftScore = left.element.areas.filter(focus.contains).count
            let rightScore = right.element.areas.filter(focus.contains).count
            return leftScore == rightScore ? left.offset < right.offset : leftScore > rightScore
        }
        return [first] + rest.map(\.element)
    }
}
